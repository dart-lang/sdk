// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:analysis_server/lsp_protocol/protocol.dart';
import 'package:analysis_server/protocol/protocol_generated.dart';
import 'package:analysis_server/src/analysis_server.dart';
import 'package:analysis_server/src/lsp/error_or.dart';
import 'package:analysis_server/src/lsp/handlers/custom/migration/migration_extensions.dart';
import 'package:analysis_server/src/lsp/handlers/custom/migration/migration_registry.dart';
import 'package:analysis_server/src/lsp/handlers/custom/migration/migration_schedule.dart';
import 'package:analysis_server/src/lsp/handlers/custom/migration/migration_summary_builder.dart';
import 'package:analysis_server/src/lsp/progress.dart';
import 'package:analysis_server/src/lsp/temporary_overlay_operation.dart';
import 'package:analysis_server/src/services/correction/bulk_fix_processor.dart';
import 'package:analysis_server/src/utilities/package_config.dart';
import 'package:analysis_server/src/utilities/pubspec.dart';
import 'package:analysis_server_plugin/src/correction/dart_change_workspace.dart';
import 'package:analyzer/file_system/file_system.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer/src/dart/analysis/driver_based_analysis_context.dart';
import 'package:analyzer/src/util/file_paths.dart' as file_paths;
import 'package:analyzer_plugin/protocol/protocol_common.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:pub_semver/pub_semver.dart';

/// An orchestrator that performs package migrations across one or more target
/// packages.
///
/// This runner manages a multi-stage migration pipeline:
/// 1. Runs preparatory code fixes *before* a version bump.
/// 2. Bumps the SDK version constraints in `pubspec.yaml`.
/// 3. Runs clean up code fixes *after* a version bump.
///
/// Those stages run against one [MigrationRound] at a time. A
/// [MigrationSchedule] decides which packages are in each round and how far
/// each one still has to go; this runner only carries out a round it's handed.
class MigrationRunner({
  required AnalysisServer server,
  required final List<PubspecTarget> pubspecTargets,
  required final MigrationSummaryBuilder summaryBuilder,

  /// The target SDK version to migrate toward in a multi-version migration.
  ///
  /// When `null`, the runner executes a single version step.
  final Version? targetSdk,

  /// The progress reporter used to emit stage updates to the client.
  ProgressReporter? progressReporter,
}) extends TemporaryOverlayOperation {
  /// Why each package that failed validation or a step stopped.
  ///
  /// A package that stopped without failing validation or a step has no entry,
  /// and analytics counts it as held back.
  final Map<MigratingPackage, _MigrationFailureReason> _failures = {};

  final List<SourceFileEdit> _fileEdits = [];

  /// The round in which each package's SDK constraint was last raised.
  final Map<MigratingPackage, MigrationRound> _lastBumpRounds = {};

  final ProgressReporter _progressReporter =
      progressReporter ?? ProgressReporter.noop;

  /// The time this migration started, in milliseconds since the epoch, which
  /// is sent with each of its analytics events to group them.
  final int _migrateSessionId = DateTime.now().millisecondsSinceEpoch;

  this : super(server);

  /// Whether any package was last raised to an SDK version that has clean up
  /// fixes to look for.
  bool get _hasCleanUpToCheck => _lastBumpRounds.values.any(
    (round) => cleanUpLintsRegistry[round.toSdkVersion]?.isNotEmpty ?? false,
  );

  /// Runs the migration runner.
  ///
  /// The migration is executed based on the provided [steps]:
  /// - [MigrationStep.Prepare]: Runs preparatory code fixes *before*
  ///   the version bump. These fixes prepare the code to be compatible with the
  ///   target version.
  /// - [MigrationStep.Bump]: Updates the SDK constraint in `pubspec.yaml`
  ///   to the target version. If `MigrationStep.Prepare` was not run, this step
  ///   will fail if there are any outstanding preparatory fixes required.
  /// - [MigrationStep.Cleanup]: Runs cleanup code fixes *after*
  ///   the version bump. These fixes utilize features or fix lints/warnings
  ///   newly introduced in the target version.
  ///
  /// Clean up only runs when requested. Otherwise the summary lists the clean
  /// up fixes each raised package could still apply, without applying them.
  Future<ErrorOr<List<SourceFileEdit>>> computeEdits(
    List<MigrationStep> steps,
  ) async {
    await _progressReporter.begin('Migrating package(s)');
    try {
      return await pauseSchedulerWithTemporaryOverlays(
        () => _computeMigrationEdits(steps),
      );
    } finally {
      await _progressReporter.end();
    }
  }

  Future<void> _applyAndRecordEdits(ChangeBuilder builder) async {
    for (var fileEdit in builder.sourceChange.edits) {
      // Record the edit to be returned to the client at the end of the entire
      // migration.
      _fileEdits.add(fileEdit);
      // Apply the edit to the in-memory overlays so that subsequent analysis
      // (like the clean up step or other packages in the workspace) sees the
      // updated code.
      applyTemporaryOverlayEdits(fileEdit);
    }
    await applyOverlays();
  }

  /// Applies the fixes that prepare the package for its round's SDK version.
  Future<_StepOutcome> _applyPreparatoryFixes(
    _ValidatedPackage validated,
  ) async {
    var package = validated.package;
    var round = validated.round;
    _reportProgress(
      '${package.displayName}: ${round.fromSdkVersion} -> '
      '${round.toSdkVersion} (prepare)',
    );

    var versionSummary = package.versionSummaryFor(round);
    var builder = await _createBuilder();
    var fixes = await _runBulkFixes(
      versionSummary: versionSummary,
      context: validated.context,
      codes: preparatoryCodesFor(round.toSdkVersion),
      restrictToCodes: true,
      builder: builder,
    );
    if (fixes == null) {
      _failures[package] = _MigrationFailureReason.prepareException;
      return _StepOutcome.failed;
    }

    versionSummary.recordPreparatoryChanges(fixes);
    await _applyAndRecordEdits(builder);

    return _StepOutcome.completed;
  }

  /// Bumps the package's SDK constraint in `pubspec.yaml` and
  /// `.dart_tool/package_config.json`.
  Future<_StepOutcome> _bump(_ValidatedPackage validated) async {
    var package = validated.package;
    var round = validated.round;
    _reportProgress(
      '${package.displayName}: ${round.fromSdkVersion} -> '
      '${round.toSdkVersion} (bump)',
    );

    var versionSummary = package.versionSummaryFor(round);
    var builder = await _createBuilder();
    await _bumpPubspecConstraint(package.file, validated.bumpEdit, builder);

    var bumpSuccess = _bumpPackageConfig(
      package.file,
      package.displayName,
      validated.bumpEdit,
    );
    if (!bumpSuccess) {
      versionSummary.recordFailure(
        'Failed to update .dart_tool/package_config.json for '
        '"${package.displayName}". Try running "dart pub get" to update '
        'the package configuration, then re-run the migration.',
      );
      _failures[package] = _MigrationFailureReason.packageConfig;
      return _StepOutcome.failed;
    }

    versionSummary.recordBump(
      originalConstraint: validated.bumpEdit.originalConstraint,
      newConstraint: validated.bumpEdit.newConstraint,
    );
    _lastBumpRounds[package] = round;
    await _applyAndRecordEdits(builder);

    return _StepOutcome.completed;
  }

  /// Adds a temporary overlay for `package_config.json` with the updated
  /// language version so that subsequent analysis (such as the cleanup step)
  /// evaluates code using the target language version.
  bool _bumpPackageConfig(
    File pubspecFile,
    String packageName,
    PubspecEdit versionBumpEdit,
  ) {
    var packageConfigPath = server.resourceProvider.pathContext.join(
      pubspecFile.parent.path,
      file_paths.dotDartTool,
      file_paths.packageConfigJson,
    );
    var packageConfigFile = server.resourceProvider.getFile(packageConfigPath);
    if (!packageConfigFile.exists) return false;

    var packageConfigJson = packageConfigFile.readAsStringSync();
    var updatedJson = updatePackageLanguageVersion(
      packageConfigJson,
      packageName: packageName,
      languageVersion: versionBumpEdit.targetVersion,
    );
    if (updatedJson == null) return false;

    applyTemporaryOverlay(packageConfigPath, updatedJson, packageConfigJson);
    return true;
  }

  /// Applies the pubspec SDK constraint bump edit to [builder].
  Future<void> _bumpPubspecConstraint(
    File pubspecFile,
    PubspecEdit versionBumpEdit,
    ChangeBuilder builder,
  ) async {
    await builder.addYamlFileEdit(pubspecFile.path, (builder) {
      builder.addSimpleReplacement(
        SourceRange(versionBumpEdit.offset, versionBumpEdit.length),
        versionBumpEdit.newConstraint,
      );
    });
  }

  /// Runs clean up fixes for [package] at [targetVersion], the version it is on
  /// after [round].
  ///
  /// Applies the clean up edits to the temporary overlays and records the
  /// corresponding file edits. Returns [_StepOutcome.failed] if an
  /// error occurs.
  Future<_StepOutcome> _cleanup(
    MigratingPackage package,
    MigrationRound round,
    Version targetVersion,
  ) async {
    _reportProgress('${package.displayName}: $targetVersion (cleanup)');

    var versionSummary = package.versionSummaryFor(round);
    var cleanUpChangeBuilder = await _createBuilder();
    // TODO(kallentu): Allow the user to choose which clean up fixes to apply.
    var cleanUpFixDetails = await _computeCleanUpFixes(
      package,
      targetVersion,
      versionSummary: versionSummary,
      builder: cleanUpChangeBuilder,
    );
    if (cleanUpFixDetails == null) {
      _failures[package] = _MigrationFailureReason.cleanupException;
      return _StepOutcome.failed;
    }

    versionSummary.recordCleanUpChanges(cleanUpFixDetails);
    await _applyAndRecordEdits(cleanUpChangeBuilder);

    return _StepOutcome.completed;
  }

  /// Computes the clean up fixes registered for [sdkVersion] into [builder].
  ///
  /// Returns `null` if computing the fixes failed. Returns no fixes if
  /// [sdkVersion] registers none or the package's analysis context is gone.
  ///
  /// A failure or a lost context is recorded in [versionSummary] unless it's
  /// `null`.
  Future<List<BulkFix>?> _computeCleanUpFixes(
    MigratingPackage package,
    Version sdkVersion, {
    required VersionMigrationSummary? versionSummary,
    required ChangeBuilder builder,
  }) async {
    var lintCodes = cleanUpLintsRegistry[sdkVersion] ?? const [];
    if (lintCodes.isEmpty) return const [];

    // Retrieve the updated analysis context to ensure cleanup fixes are
    // computed against the newly applied overlays and bumped SDK constraint.
    var context = server.contextManager.getContextFor(package.file.path);
    if (context == null) {
      versionSummary?.recordSkipped('Context lost after pubspec update.');
      return const [];
    }

    return _runBulkFixes(
      versionSummary: versionSummary,
      context: context,
      codes: lintCodes,
      builder: builder,
    );
  }

  Future<ErrorOr<List<SourceFileEdit>>> _computeMigrationEdits(
    List<MigrationStep> steps,
  ) async {
    var stopwatch = Stopwatch()..start();
    var schedule = MigrationSchedule.plan(
      pubspecs: pubspecTargets,
      summaryBuilder: summaryBuilder,
      targetSdkVersion: targetSdk,
      steps: steps,
    );

    int? cleanupCheckDurationMs;
    try {
      for (
        var round = schedule.nextRound();
        round != null;
        round = schedule.nextRound()
      ) {
        var roundStopwatch = Stopwatch()..start();
        var stepDurations = await _runRound(schedule, round, steps);
        schedule.completeRound(round);
        _sendRoundMetrics(
          round,
          stepDurations,
          totalDurationMs: roundStopwatch.elapsedMilliseconds,
        );
      }
      // Without any clean up fixes to look for, there's no check to run, so no
      // duration is sent rather than one of 0.
      if (!steps.runCleanup && _hasCleanUpToCheck) {
        var cleanupCheckStopwatch = Stopwatch()..start();
        await _recordAvailableCleanUp();
        cleanupCheckDurationMs = cleanupCheckStopwatch.elapsedMilliseconds;
      }
    } finally {
      // Revert all temporary overlays back to their original state.
      await revertOverlays();
    }

    _sendRunMetrics(
      schedule,
      steps,
      durationMs: stopwatch.elapsedMilliseconds,
      cleanupCheckDurationMs: cleanupCheckDurationMs,
    );
    return success(_fileEdits);
  }

  Future<ChangeBuilder> _createBuilder() async {
    return ChangeBuilder(
      workspace: DartChangeWorkspace(await server.currentSessions),
    );
  }

  /// Returns a list of incompatible dependency package names if any
  /// dependencies do not support [sdkVersion].
  List<String> _getIncompatibleDependencies(
    DriverBasedAnalysisContext context,
    MigratingPackage package,
    Version sdkVersion,
  ) {
    var packageDependencies = context.contextRoot.workspace.packages.packages
        .where(
          (dependency) =>
              dependency.rootFolder.path != package.file.parent.path,
        );
    var incompatibleDeps = checkDependencyCompatibility(
      packages: packageDependencies,
      targetVersion: sdkVersion,
    );
    if (incompatibleDeps.isNotEmpty) {
      incompatibleDeps.sort();
    }
    return incompatibleDeps;
  }

  /// Records, without applying them, the clean up fixes that each package
  /// could still apply at the last SDK version it was raised to.
  Future<void> _recordAvailableCleanUp() async {
    for (var MapEntry(key: package, value: round) in _lastBumpRounds.entries) {
      var sdkVersion = round.toSdkVersion;
      _reportProgress(
        '${package.displayName}: $sdkVersion (checking for optional cleanup)',
      );
      var fixes = await _computeCleanUpFixes(
        package,
        sdkVersion,
        // Null summary prevents reporting any failures while collecting
        // optional clean up fixes. Any fixes are recorded as available
        // changes.
        versionSummary: null,
        builder: await _createBuilder(),
      );
      // The main migration has already finished, so a failure here only drops
      // this package from the summary's list of optional clean up fixes.
      if (fixes == null) continue;

      package.versionSummaryFor(round).recordAvailableCleanUpChanges(fixes);
    }
  }

  /// Reports progress with the current stage [message].
  void _reportProgress(String message) {
    _progressReporter.report(message);
  }

  /// Fails when the package's code isn't ready for its round's SDK version.
  ///
  /// Bumping without a prepare step would otherwise raise the SDK constraint
  /// of code that the new version breaks.
  Future<_StepOutcome> _requirePreparedCode(_ValidatedPackage validated) async {
    var package = validated.package;
    var round = validated.round;
    var versionSummary = package.versionSummaryFor(round);
    var fixes = await _runBulkFixes(
      versionSummary: versionSummary,
      context: validated.context,
      codes: preparatoryCodesFor(round.toSdkVersion),
      restrictToCodes: true,
      builder: await _createBuilder(),
    );
    if (fixes == null) {
      _failures[package] = _MigrationFailureReason.prepareException;
      return _StepOutcome.failed;
    }
    if (fixes.isEmpty) return _StepOutcome.completed;

    versionSummary.recordFailure(
      'Package "${package.displayName}" requires pre-bump fixes '
      'before the SDK constraint can be bumped.',
    );
    _failures[package] = _MigrationFailureReason.prepareNeeded;
    return _StepOutcome.failed;
  }

  /// Runs bulk fixes for the given [codes] in the specified migration step.
  ///
  /// When [restrictToCodes] is `true`, only fixes for [codes] are computed.
  /// Otherwise [codes] are enabled as *additional* lints alongside existing
  /// warnings and enabled lints.
  ///
  /// Returns the list of bulk fixes applied, or `null` if the step failed.
  Future<List<BulkFix>?> _runBulkFixes({
    required VersionMigrationSummary? versionSummary,
    required DriverBasedAnalysisContext context,
    required List<String> codes,
    required ChangeBuilder builder,
    bool restrictToCodes = false,
  }) async {
    if (codes.isEmpty) return const [];

    try {
      var workspace = DartChangeWorkspace([context.driver.currentSession]);
      // TODO(kallentu): Use an IterativeBulkFixProcessor to loop until code
      // stabilizes.
      var processor = restrictToCodes
          ? BulkFixProcessor(
              workspace,
              byteStore: server.byteStore,
              builder: builder,
              codes: codes,
            )
          : BulkFixProcessor.withAdditionalLints(
              workspace,
              byteStore: server.byteStore,
              builder: builder,
              additionalLintCodes: codes,
            );

      // TODO(kallentu): Check for and report unfixed preparatory step
      // diagnostics.
      await processor.fixErrors([context]);

      return processor.fixDetails;
    } catch (e) {
      versionSummary?.recordFailure('Exception: $e');
      return null;
    }
  }

  /// Runs one SDK version step for every package in [round], and returns how
  /// long each of [steps] took.
  ///
  /// Each step completes for the whole round before the next one starts. Once
  /// a round holds more than one package that becomes a barrier: no package
  /// would be analyzed against a workspace in which another had already moved
  /// on, computing fixes for a state that never existed.
  Future<_StepDurations> _runRound(
    MigrationSchedule schedule,
    MigrationRound round,
    List<MigrationStep> steps,
  ) async {
    int? prepareDurationMs;
    int? bumpDurationMs;
    int? cleanupDurationMs;
    if (steps.runPrepare || steps.runBump) {
      // Everything that can stop a package is checked before anything is
      // changed, so a package that can't get there produces no edits at all.
      var validatedPackages = <_ValidatedPackage>[];
      for (var package in round.packages) {
        if (package.isStopped) continue;
        var validated = _validate(package, round);
        if (validated == null) {
          schedule.stop(package);
        } else {
          validatedPackages.add(validated);
        }
      }

      // Without a prepare step, the check that the code is prepared belongs to
      // the bump step, so its time counts toward the bump.
      var stepStopwatch = Stopwatch()..start();
      for (var validated in validatedPackages) {
        await _runStep(schedule, validated.package, () {
          return steps.runPrepare
              ? _applyPreparatoryFixes(validated)
              : _requirePreparedCode(validated);
        });
      }
      if (steps.runPrepare) {
        prepareDurationMs = stepStopwatch.elapsedMilliseconds;
        stepStopwatch.reset();
      }

      if (steps.runBump) {
        for (var validated in validatedPackages) {
          await _runStep(schedule, validated.package, () => _bump(validated));
        }
        bumpDurationMs = stepStopwatch.elapsedMilliseconds;
      }
    }

    if (steps.runCleanup) {
      // Clean up fixes are for the SDK version the packages are on now, which
      // is where they started if nothing bumped them.
      var sdkVersion = steps.runBump
          ? round.toSdkVersion
          : round.fromSdkVersion;
      var cleanupStopwatch = Stopwatch()..start();
      for (var package in round.packages) {
        await _runStep(schedule, package, () {
          return _cleanup(package, round, sdkVersion);
        });
      }
      cleanupDurationMs = cleanupStopwatch.elapsedMilliseconds;
    }

    return _StepDurations(
      prepare: prepareDurationMs,
      bump: bumpDurationMs,
      cleanup: cleanupDurationMs,
    );
  }

  /// Runs [step] for [package], unless it has already stopped, and stops it in
  /// [schedule] if the step fails.
  Future<void> _runStep(
    MigrationSchedule schedule,
    MigratingPackage package,
    Future<_StepOutcome> Function() step,
  ) async {
    if (package.isStopped) return;
    if (await step() == _StepOutcome.failed) {
      schedule.stop(package);
    }
  }

  /// Sends one round event for [round], whose steps took [stepDurations] and
  /// which took [totalDurationMs] in all.
  ///
  /// A stopped package in [round] with no entry in [_failures] was held back by
  /// a dependent.
  ///
  /// Only packages in [round] are counted, so a held-back dependency at a
  /// higher SDK version is never reported. For example, if `app` on 3.11
  /// depends on `core` on 3.12 and `app` fails in the 3.11 round, `core` is
  /// stopped before it ever enters a round.
  void _sendRoundMetrics(
    MigrationRound round,
    _StepDurations stepDurations, {
    required int totalDurationMs,
  }) {
    var failures = <_MigrationFailureReason, int>{};
    for (var package in round.packages) {
      if (!package.isStopped) continue;
      var reason = _failures[package] ?? _MigrationFailureReason.heldBack;
      failures[reason] = (failures[reason] ?? 0) + 1;
    }
    // One JSON-encoded map, such as `{"b2":1,"h1":1}`, so that each reason
    // doesn't need its own analytics parameter. Reasons are in declaration
    // order, so the same failures always give the same string.
    var encodedFailures = failures.isEmpty
        ? null
        : json.encode({
            for (var reason in _MigrationFailureReason.values)
              reason.code: ?failures[reason],
          });
    server.analyticsManager.sendMigrationRound(
      fromSdkVersion: round.fromSdkVersion.majorMinor,
      packagesAtStart: round.packages.length,
      packagesAtEnd: round.packages
          .where((package) => !package.isStopped)
          .length,
      failures: encodedFailures,
      prepareDurationMs: stepDurations.prepare,
      bumpDurationMs: stepDurations.bump,
      cleanupDurationMs: stepDurations.cleanup,
      totalDurationMs: totalDurationMs,
      migrateSessionId: _migrateSessionId,
    );
  }

  /// Sends one run event for this migration, which runs [steps] as planned by
  /// [schedule].
  ///
  /// [durationMs] is the time from when the migration started, after any
  /// analysis in progress finished, until the edits are computed and the
  /// temporary overlays are reverted.
  ///
  /// [cleanupCheckDurationMs] is the time spent looking for the clean up fixes
  /// that the summary lists without applying them. It's `null` when the user
  /// opted in to the clean up step, which applies them instead, or when there
  /// were no clean up fixes to look for.
  void _sendRunMetrics(
    MigrationSchedule schedule,
    List<MigrationStep> steps, {
    required int durationMs,
    required int? cleanupCheckDurationMs,
  }) {
    // The event is sent even when every package is skipped, so a request with
    // nothing to migrate is still counted. The versions come from the plan
    // rather than from a round, since no round runs in that case.
    var fromSdkVersion = schedule.lowestSupportedSdkVersion;
    var toSdkVersion = targetSdk;
    if (toSdkVersion == null && fromSdkVersion != null) {
      // Without the prepare or bump step, packages stay at the version they're
      // on.
      toSdkVersion = steps.runPrepare || steps.runBump
          ? nextSdkVersion(fromSdkVersion)
          : fromSdkVersion;
    }
    server.analyticsManager.sendMigrationRun(
      fromSdkVersion: fromSdkVersion?.majorMinor,
      toSdkVersion: toSdkVersion?.majorMinor,
      targetSdk: targetSdk != null,
      prepare: steps.runPrepare,
      bump: steps.runBump,
      cleanup: steps.runCleanup,
      apply: summaryBuilder.apply,
      durationMs: durationMs,
      cleanupCheckDurationMs: cleanupCheckDurationMs,
      migrateSessionId: _migrateSessionId,
    );
  }

  /// Checks everything that can stop [package] from reaching [round]'s SDK
  /// version, before anything has been changed.
  ///
  /// Returns `null` if it can't get there.
  _ValidatedPackage? _validate(MigratingPackage package, MigrationRound round) {
    var versionSummary = package.versionSummaryFor(round);

    var context = server.contextManager.getContextFor(package.file.path);
    if (context == null) {
      versionSummary.recordSkipped(
        'The package is not being analyzed. Add its directory to your '
        'workspace.',
      );
      _failures[package] = _MigrationFailureReason.notAnalyzed;
      return null;
    }

    var bumpEdit = computeEdit(package.file, round.toSdkVersion);
    if (bumpEdit == null) {
      versionSummary.recordSkipped(
        "The SDK constraint in 'pubspec.yaml' isn't in a format the migration "
        "tool can raise. Change it to '^${round.fromSdkVersion}' to continue.",
      );
      _failures[package] = _MigrationFailureReason.unsupportedConstraint;
      return null;
    }

    var incompatibleDependencies = _getIncompatibleDependencies(
      context,
      package,
      round.toSdkVersion,
    );
    if (incompatibleDependencies.isNotEmpty) {
      versionSummary.recordIncompatibleDependencies(incompatibleDependencies);
      _failures[package] = _MigrationFailureReason.incompatibleDependencies;
      return null;
    }

    return _ValidatedPackage(
      package: package,
      round: round,
      context: context,
      bumpEdit: bumpEdit,
    );
  }
}

/// Why a package stopped migrating, as reported to analytics.
///
/// Analytics gets each reason's [code] instead of the summary's messages, which
/// name packages and paths. A code is the initial of the stage or category the
/// reason belongs to, followed by a number. Codes are never reused or
/// renumbered, so old events can still be decoded.
///
/// The codes are sent as a JSON-encoded map to the number of packages that
/// stopped for each. GA4 limits each parameter value to 100 characters, and
/// each code present adds about 7, so adding many more codes might need a
/// different encoding.
enum _MigrationFailureReason(final String code) {
  /// Validation found that the package isn't being analyzed.
  notAnalyzed('v1'),

  /// Validation found an SDK constraint the migration can't raise.
  unsupportedConstraint('v2'),

  /// Validation found a dependency that doesn't support the next SDK version.
  incompatibleDependencies('v3'),

  /// Computing preparatory fixes threw.
  ///
  /// Also used when the pre-bump check throws in a bump-only round where
  /// `prepareDurationMs` is omitted.
  prepareException('p1'),

  /// Bumping without the prepare step found preparatory fixes still
  /// outstanding.
  prepareNeeded('b1'),

  /// The bump couldn't update `.dart_tool/package_config.json`.
  packageConfig('b2'),

  /// Computing clean up fixes threw.
  cleanupException('c1'),

  /// A package that depends on this one stopped, so this one couldn't move
  /// past it.
  heldBack('h1'),
}

/// The milliseconds each step of one round took, which is `null` for a step
/// that didn't run.
///
/// Validation isn't timed separately. Without the prepare step, the check that
/// the code is prepared counts toward the bump.
class _StepDurations({final int? prepare, final int? bump, final int? cleanup});

/// The outcome of running one [MigrationStep] for one package.
enum _StepOutcome {
  /// The step finished, with or without making changes.
  completed,

  /// The step couldn't finish and has recorded why in the summary, so the
  /// package stops migrating.
  failed,
}

/// A package that can migrate this round, and what checking that produced.
class _ValidatedPackage({
  required final MigratingPackage package,

  /// The round the package was checked against, and the only one these results
  /// are good for.
  required final MigrationRound round,

  /// The analysis context the preparatory step is computed against.
  required final DriverBasedAnalysisContext context,

  /// The edit that raises the package's SDK constraint to the round's version.
  required final PubspecEdit bumpEdit,
});

extension on Version {
  /// The major and minor parts of this version, such as `3.11`, which is how
  /// analytics reports SDK versions.
  String get majorMinor => '$major.$minor';
}
