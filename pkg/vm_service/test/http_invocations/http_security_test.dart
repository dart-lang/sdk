// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';
import 'package:vm_service/vm_service.dart';
import '../common/expect.dart';
import '../common/service_test_common.dart';
import 'http_auth_get_vm_rpc_lib.dart' as testee_lib;

final securityTests = <IsolateTest>[
  // 1. Test legitimate GET request (should succeed)
  (VmService service, _) async {
    final wsUri = Uri.parse(service.wsUri!);
    final authority = wsUri.authority;
    final token = wsUri.pathSegments.first;
    final client = HttpClient();
    try {
      final request =
          await client.getUrl(Uri.parse('http://$authority/$token/getVM'));
      final response = await request.close();
      Expect.equals(HttpStatus.ok, response.statusCode);
      await response.drain();
    } finally {
      client.close();
    }
  },

  // 2. Test GET request with bad Host header (should be blocked with 403)
  (VmService service, _) async {
    final wsUri = Uri.parse(service.wsUri!);
    final authority = wsUri.authority;
    final token = wsUri.pathSegments.first;
    final client = HttpClient();
    try {
      final request =
          await client.getUrl(Uri.parse('http://$authority/$token/getVM'));
      request.headers.set(HttpHeaders.hostHeader, 'evil.example.com');
      final response = await request.close();
      Expect.equals(HttpStatus.forbidden, response.statusCode);
      await response.drain();
    } finally {
      client.close();
    }
  },

  // 3. Test GET request with bad Origin header (should be blocked with 403)
  (VmService service, _) async {
    final wsUri = Uri.parse(service.wsUri!);
    final authority = wsUri.authority;
    final token = wsUri.pathSegments.first;
    final client = HttpClient();
    try {
      final request =
          await client.getUrl(Uri.parse('http://$authority/$token/getVM'));
      request.headers.set('Origin', 'http://evil.example.com');
      final response = await request.close();
      Expect.equals(HttpStatus.forbidden, response.statusCode);
      await response.drain();
    } finally {
      client.close();
    }
  },

  // 4. Test DevFS PUT request without token (should be blocked with 403)
  (VmService service, _) async {
    final wsUri = Uri.parse(service.wsUri!);
    final authority = wsUri.authority;
    final client = HttpClient();
    try {
      final request =
          await client.putUrl(Uri.parse('http://$authority/devfs/test'));
      final response = await request.close();
      Expect.equals(HttpStatus.forbidden, response.statusCode);
      await response.drain();
    } finally {
      client.close();
    }
  },

  // 5. Test DevFS PUT request with wrong token (should be blocked with 403)
  (VmService service, _) async {
    final wsUri = Uri.parse(service.wsUri!);
    final authority = wsUri.authority;
    final client = HttpClient();
    try {
      final request = await client
          .putUrl(Uri.parse('http://$authority/wrong-token/devfs/test'));
      final response = await request.close();
      Expect.equals(HttpStatus.forbidden, response.statusCode);
      await response.drain();
    } finally {
      client.close();
    }
  },

  // 6. Test DevFS PUT request with correct token
  // It should pass authentication. It might fail with 500/400 later because
  // we don't provide valid DevFS headers/body, but it should NOT return 403!
  (VmService service, _) async {
    final wsUri = Uri.parse(service.wsUri!);
    final authority = wsUri.authority;
    final token = wsUri.pathSegments.first;
    final client = HttpClient();
    try {
      final request =
          await client.putUrl(Uri.parse('http://$authority/$token/devfs/test'));
      final response = await request.close();
      Expect.isTrue(response.statusCode != HttpStatus.forbidden);
      await response.drain();
    } finally {
      client.close();
    }
  },

  // 7. Test GET request with a cross-site Sec-Fetch-Site header and no Origin
  // header (should be blocked with 403)
  (VmService service, _) async {
    final wsUri = Uri.parse(service.wsUri!);
    final authority = wsUri.authority;
    final token = wsUri.pathSegments.first;
    final client = HttpClient();
    try {
      final request =
          await client.getUrl(Uri.parse('http://$authority/$token/getVM'));
      request.headers.set('Sec-Fetch-Site', 'cross-site');
      final response = await request.close();
      Expect.equals(HttpStatus.forbidden, response.statusCode);
      await response.drain();
    } finally {
      client.close();
    }
  },

  // 8. Test GET requests with an allowed Sec-Fetch-Site header and no Origin
  // header (should succeed)
  (VmService service, _) async {
    final wsUri = Uri.parse(service.wsUri!);
    final authority = wsUri.authority;
    final token = wsUri.pathSegments.first;
    final client = HttpClient();
    try {
      for (final site in ['same-origin', 'same-site', 'none']) {
        final request =
            await client.getUrl(Uri.parse('http://$authority/$token/getVM'));
        request.headers.set('Sec-Fetch-Site', site);
        final response = await request.close();
        Expect.equals(HttpStatus.ok, response.statusCode);
        await response.drain();
      }
    } finally {
      client.close();
    }
  },
];

void main([args = const <String>[]]) {
  final harness = IsolateTestHarness(
    'http_auth_get_vm_rpc_lib.dart',
    args,
  );
  for (final test in securityTests) {
    harness.addCustomTest(test);
  }
  harness.run(testeeMain: testee_lib.main, useAuthToken: true);
}
