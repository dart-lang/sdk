## 0.3.28-dev

- Require version `14.9.0-dev` of the `analyzer` package.
- Require version `0.14.22-dev` of the `analyzer_plugin` package.

## 0.3.27

- Require version `14.8.0` of the `analyzer` package.
- Require version `0.14.21` of the `analyzer_plugin` package.

## 0.3.26

- Require version `14.7.0` of the `analyzer` package.
- Require version `0.14.20` of the `analyzer_plugin` package.

## 0.3.25

- Require version `14.6.0` of the `analyzer` package.
- Require version `0.14.19` of the `analyzer_plugin` package.

## 0.3.24

- Require version `14.5.0` of the `analyzer` package.
- Require version `0.14.18` of the `analyzer_plugin` package.

## 0.3.23

- Improve performance of plugin analysis in cases where all of the enabled
  plugin rules in a given plugin isolate are "parse-only" rules which have a
  `true` value for `canUseParsedResult`.
- Improve performance of plugin analysis in cases where plugins are enabled
  in subdirectories of a workspace.
- Require version `14.4.0` of the `analyzer` package.
- Require version `0.14.17` of the `analyzer_plugin` package.

## 0.3.22

- Require version `14.3.0` of the `analyzer` package.
- Require version `0.14.16` of the `analyzer_plugin` package.

## 0.3.21

- Require version `14.2.0` of the `analyzer` package.
- Require version `0.14.15` of the `analyzer_plugin` package.

## 0.3.20

- Avoid an issue where one plugin's configuration, as specified in analysis
  options, would bleed into another's. This effectively would remove one or
  more plugin configurations.
- Fix an issue with Dart SDKs <= 3.12.x, where `dart analyze` could spin
  indefinitely.
- Require version `14.1.0` of the `analyzer` package.
- Require version `0.14.14` of the `analyzer_plugin` package.
- Allows fixes to be applied to the whole file with `multiFixKind` and the valid `applicability` options.

## 0.3.19

- Require version `14.0.0` of the `analyzer` package.
- Require version `0.14.13` of the `analyzer_plugin` package.

## 0.3.18

- Require version `13.3.0` of the `analyzer` package.
- Require version `0.14.12` of the `analyzer_plugin` package.

## 0.3.17

- Require version `13.2.0` of the `analyzer` package.
- Require version `0.14.11` of the `analyzer_plugin` package.
- Export the following classes from `analyzer_plugin` for convenience:
  - `ChangeBuilder` (along with `ChangeWorkspace`, `EditBuilder`,
    `FileEditBuilder`, `LinkedEditBuilder`, `DartFileEditBuilder`,
    `DartEditBuilder`, `DartLinkedEditBuilder`, `ImportLibraryElementResult`,
    `YamlFileEditBuilder`, `YamlEditBuilder`, `YamlLinkedEditBuilder`,
    `LinkedEditSuggestionKind`, `Position`, and `SourceChange`, which are found
    in `ChangeBuilder`'s public API.
  - `AssistKind`
  - `FixKind`
  - `RangeFactory` (and the `range` singleton instance)

## 0.3.16

- Require version `13.1.0` of the `analyzer` package.
- Require version `0.14.10` of the `analyzer_plugin` package.
- Overhaul the plugin server which decides what files to re-analyze after
  various events, including overlay changes (in the IDE), file watch events,
  etc. This change results in better results caching, so that, generally
  speaking, fewer files need to be re-analyzed while making changes in the IDE.

## 0.3.15

- Add "plugin shutdown" support. Override `Plugin.shutdown` to take actions
  like cleaning up resources.
- Require version `13.0.0` of the `analyzer` package.
- Require version `0.14.9` of the `analyzer_plugin` package.

## 0.3.14

- Require version `12.1.0` of the `analyzer` package.
- Require version `0.14.8` of the `analyzer_plugin` package.

## 0.3.13

- Require version `12.0.0` of the `analyzer` package.
- Require version `0.14.7` of the `analyzer_plugin` package.

## 0.3.12-dev

- Require version `11.1.0-dev` of the `analyzer` package.
- Require version `0.14.6-dev` of the `analyzer_plugin` package.

## 0.3.11

- Files which are excluded in analysis options are no longer analyzed by
  analyzer plugins.
- Require version `^11.0.0-0` of the `analyzer` package.
- Require version `0.14.5-dev` of the `analyzer_plugin` package.

## 0.3.10-dev

- Require version `10.3.0-dev` of the `analyzer` package.
- Require version `0.14.5-dev` of the `analyzer_plugin` package.

## 0.3.10

- Require version `10.2.0` of the `analyzer` package.
- Require version `0.14.4` of the `analyzer_plugin` package.

## 0.3.9

- Require version `10.1.0` of the `analyzer` package.
- Require version `0.14.3` of the `analyzer_plugin` package.

## 0.3.8

- Rules are more properly namespaced in the plugin in which they are registered,
  which means in particular that `// ignore` comments work when there are two
  plugins registering rules with the same name. Dart 3.12 is required for this
  change to take effect.
- Require version `10.0.2` of the `analyzer` package.

## 0.3.7

- Require version `10.0.1` of the `analyzer` package.

## 0.3.6

- Fix issue with displaying diagnostic context messages in IDEs.

## 0.3.5

- Require version `10.0.0` of the `analyzer` package.
- Require version `0.14.0` of the `analyzer_plugin` package.
- `PluginRegistry.registerFixForRule` now accepts a `DiagnosticCode` (a
  supertype of the old parameter type, `LintCode`).
- Fixes can now be suggested and applied in part files. (Thanks @FMorschel)
- `AnalysisRuleVisitor.afterLibrary` is now properly supported.
- Various documentation improvements.

## 0.3.4

- Require version `9.0.0` of the `analyzer` package.

## 0.3.3

- Require version `8.4.0` of the `analyzer` package.

## 0.3.2

- Fix support for automatic re-analysis of '*.dart' files _added_, both on-disk
  and for files added in the IDE.

## 0.3.1

- Write more of a README.
- Perform less redundant work when producing diagnostics.

## 0.3.0

- Require version `8.2.0` of the `analyzer` package.
- Require Dart SDK `^3.9.0`.
- Add support for automatic re-analysis of files changed on-disk (as opposed to
  file contents changed in the IDE, which is already supported).
- Add support for analyzing and reporting diagnostics in part files.
- Add support for `RuleContext.isInLibDir` and `RuleContext.package`.
- Add support for priority files in an IDE.
- Correct the text range over which fixes are calculated.
- Breaking change: a `Plugin` class must now implement `String get name`.

## 0.2.2

- Require version `8.1.1` of the `analyzer` package.

## 0.2.1

- Require version `^8.1.0` of the `analyzer` package.

## 0.2.0

- Require version `^8.0.0` of the `analyzer` package.
- Require Dart SDK version `^3.5.0`.
- Plugins can now register assists. See the [documentation][writing assists]
  for details.
- With the initial release of the new `analyzer_testing` package, there is now
  a framework for testing analysis rules. See the
  [documentation][testing_rules] for details.
- Added documentation for several features:
  - [writing fixes][]
  - [writing assists][]
  - [enabling lint rules][]
- Require that CorrectionProducers registered as fixes have a non-`null`
  `fixKind`, and that CorrectionProducers registered as assists have a
  non-`null` `assistKind`.
- Various performance improvements are included.
- Breaking change: The `DartFixContext.librariesWithExtensions` method now
  accepts a `Name` instead of a `String`, and only yields library elements that
  actually export an extension with a member of the given name.
- `CorrectionProducer.errorLength` is renamed
  `CorrectionProducer.diagnosticLength`.
- `CorrectionProducer.errorOffset` is renamed
  `CorrectionProducer.diagnosticOffset`.
- `FixContext.error` is renamed `FixContext.diagnostic`.
- The new minimum analyzer version contains a number of API changes that should
  be noted for use in this package:
  - `ErrorCode` is renamed `DiagnosticCode`.
  - `AnalysisError` is renamed `Diagnostic`. This class's `errorCode` field is
    now named `diagnosticCode`.
  - `ErrorListener` is renamed `DiagnosticListener`.
  - `ErrorReporter` is renamed `DiagnosticReporter`.
  - `LintRule` is split into two classses: `AnalysisRule`, for rules which
    report exactly one code, and `MultiAnalysisRule`, for rules which report
    multiple codes. These classes are public API. Classes that used to extend
    `LintRule` and either implemented the `lintCode` getter or the `lintCodes`
    getter now must implement `diagnosticCode` (for `AnalysisRule`) or
    `diagnosticCodes` (for `MultiAnalysisRule`).
  - `NodeLintRegistry` is renamed `RuleVisitorRegistry`. It is now public API.
  - A `LintCode`'s severity can now be specified when in the constructor call.
  - `LinterContext` is renamed `RuleContext`. It is now public API.
  - `LinterContextWithParsedResults` is renamed `RuleContextWithParsedResults`.
  - `LinterContextWithResolvedResults` is renamed
    `RuleContextWithResolvedResults`.
  - `LintRuleUnitContext` is renamed `RuleUnitContext`. It is now public API.
  - `CorrectionProducer.inheritanceManager` is deprecated, in favor of the
    methods found on `InterfaceElement`.

[testing_rules]: https://github.com/dart-lang/sdk/blob/main/pkg/analysis_server_plugin/doc/testing_rules.md
[writing fixes]: https://github.com/dart-lang/sdk/blob/main/pkg/analysis_server_plugin/doc/writing_fixes.md
[writing assists]: https://github.com/dart-lang/sdk/blob/main/pkg/analysis_server_plugin/doc/writing_assists.md
[enabling lint rules]: https://github.com/dart-lang/sdk/blob/main/pkg/analysis_server_plugin/doc/using_plugins.md#enabling-a-lint-rule

## 0.1.0-dev.1

- Initial release
