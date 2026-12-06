import 'dart:io';

import 'package:campus_notify/ai/ai_service.dart';
import 'package:campus_notify/features/auth/data/datasources/token_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Test keamanan Week 15 (lihat docs/security-review.md).
void main() {
  group('SEC-001: API key tidak boleh ada di URL', () {
    test('key dikirim lewat header, bukan query string', () async {
      FlutterSecureStorage.setMockInitialValues({'ai_api_key': 'KEY-UJI-123'});
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(
          '{"candidates":[{"content":{"parts":[{"text":"ok"}]}}]}',
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      await AiService(client: client).ask('Halo');

      expect(captured.url.toString(), isNot(contains('KEY-UJI-123')));
      expect(captured.url.queryParameters, isNot(contains('key')));
      expect(captured.headers['x-goog-api-key'], 'KEY-UJI-123');
    });
  });

  group('SEC-005: siklus hidup token', () {
    test('save lalu readAccess/readRefresh mengembalikan nilai', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final store = TokenStore();

      await store.save(access: 'a-1', refresh: 'r-1');

      expect(await store.readAccess(), 'a-1');
      expect(await store.readRefresh(), 'r-1');
    });

    test('clear (logout) menghapus access dan refresh token', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final store = TokenStore();
      await store.save(access: 'a-1', refresh: 'r-1');

      await store.clear();

      expect(await store.readAccess(), isNull);
      expect(await store.readRefresh(), isNull);
    });
  });

  group('SEC-002: hardening AndroidManifest', () {
    late String manifest;

    setUpAll(() {
      manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
    });

    test('backup otomatis dimatikan', () {
      expect(manifest, contains('android:allowBackup="false"'));
    });

    test('cleartext (HTTP) dilarang', () {
      expect(manifest, contains('android:usesCleartextTraffic="false"'));
    });

    test('network security config dipasang dan melarang cleartext', () {
      expect(
        manifest,
        contains(
          'android:networkSecurityConfig="@xml/network_security_config"',
        ),
      );
      final config = File(
        'android/app/src/main/res/xml/network_security_config.xml',
      ).readAsStringSync();
      expect(config, contains('cleartextTrafficPermitted="false"'));
    });
  });

  group('SEC-006: higiene secrets di repo', () {
    test('.gitignore mengecualikan keystore dan file secret', () {
      final ignore = File('.gitignore').readAsStringSync();
      for (final pattern in ['*.jks', 'key.properties', '.env']) {
        expect(ignore, contains(pattern), reason: '$pattern harus di-ignore');
      }
    });
  });
}
