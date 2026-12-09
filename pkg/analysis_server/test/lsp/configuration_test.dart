// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/lsp_protocol/protocol.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'server_abstract.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ConfigurationTest);
  });
}

@reflectiveTest
class ConfigurationTest extends AbstractLspAnalysisServerTest {
  /// When we tell the server config has changed, we expect it to immediately
  /// ask for the updated config.
  Future<void> test_configChange() async {
    setDidChangeConfigurationDynamicRegistration();

    // We must respond to the dynamic registrations, though for this test we
    // aren't verifying them (that's done in
    // `test_configurationDidChange_supported`).
    var registrations = <Registration>[];
    await monitorDynamicRegistrations(
      registrations,
      () => provideConfig(initialize, {'dart.foo': false}),
    );

    // The updateConfig helper will only complete after the server requests the
    // config.
    await updateConfig({'dart.foo': true});
  }

  Future<void> test_configurationDidChange_notSupported() async {
    // Initialize with some other dynamic capabilities just to force
    // a dynamic registration request to come through. Otherwise we'd have
    // to test that the request never came, which means waiting around for
    // some period and making the test slower.
    setTextSyncDynamicRegistration();

    var registrations = <Registration>[];
    await monitorDynamicRegistrations(registrations, () => initialize());

    var registration = registrationFor(
      registrations,
      Method.workspace_didChangeConfiguration,
    );
    expect(registration, isNull);
  }

  Future<void> test_configurationDidChange_refreshesRoots() async {
    setDidChangeConfigurationDynamicRegistration();

    await provideConfig(
      initialize,
      {}, // Empty config
    );

    // Ensure the roots are as expected before we update the config.
    expect(server.contextManager.includedPaths, equals([projectFolderPath]));
    expect(server.contextManager.excludedPaths, isEmpty);

    // Notify the server of updated config that includes an excluded path.
    var excludedFolderPath = join(projectFolderPath, 'excluded');
    await updateConfig({
      'analysisExcludedFolders': [excludedFolderPath],
    });

    // Ensure the roots were updated by the config change.
    expect(server.contextManager.includedPaths, equals([projectFolderPath]));
    expect(server.contextManager.excludedPaths, equals([excludedFolderPath]));
  }

  Future<void> test_configurationDidChange_supported() async {
    setDidChangeConfigurationDynamicRegistration();

    var registrations = <Registration>[];
    await monitorDynamicRegistrations(registrations, initialize);

    var registration = registrationFor(
      registrations,
      Method.workspace_didChangeConfiguration,
    );
    expect(registration, isNotNull);
  }

  Future<void> test_configurationRequest_notSupported() async {
    var didGetConfigRequest = false;
    requestsFromServer
        .where((n) => n.method == Method.workspace_configuration)
        .listen((_) => didGetConfigRequest = true);

    await initialize();
    await pumpEventQueue();

    expect(didGetConfigRequest, isFalse);
  }

  Future<void> test_configurationRequest_supported() async {
    setConfigurationSupport();

    var configRequest = requestsFromServer.firstWhere(
      (n) => n.method == Method.workspace_configuration,
    );
    expect(configRequest, completes);

    await initialize();
    await pumpEventQueue();
  }

  /// Having analysisExcludedFolders set (which causes fetching config to
  /// determine that analysis roots might be affected) should not cause two
  /// analysis context builds at initial startup.
  Future<void>
  test_initialize_analysisExcludedFolders_singleContextBuild() async {
    var excludedFolderPath = join(projectFolderPath, 'excluded');
    await provideConfig(initialize, {
      'analysisExcludedFolders': [excludedFolderPath],
    });

    expect(server.contextBuilds, 1);
    expect(server.contextManager.includedPaths, equals([projectFolderPath]));
    expect(server.contextManager.excludedPaths, equals([excludedFolderPath]));
  }

  /// An invalid response fetching config should not prevent analysis contexts
  /// from being built.
  Future<void> test_initialize_invalidConfigResult_refreshesRoots() async {
    setConfigurationSupport();

    await handleExpectedRequest<ResponseMessage, ConfigurationParams, Object?>(
      Method.workspace_configuration,
      ConfigurationParams.fromJson,
      initialize,
      handler: (_) async => const <Object?>[],
    );

    expect(server.contextBuilds, 1);
    expect(server.contextManager.includedPaths, equals([projectFolderPath]));
  }

  /// Having showTodos set (which causes fetching config to determine that
  /// analysis results might be affected) should not cause two analysis context
  /// builds at initial startup.
  Future<void> test_initialize_showTodos_singleContextBuild() async {
    const contents = '''
// TODO: This
String a = "";
''';
    newFile(mainFilePath, contents);

    await provideConfig(initialize, {'showTodos': true});
    await workspaceAnalysisComplete();

    expect(server.contextBuilds, 1);
    expect(server.contextManager.includedPaths, equals([projectFolderPath]));
    expect(diagnostics[mainFileUri], hasLength(1));
  }
}
