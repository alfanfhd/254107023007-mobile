import 'package:campus_notify/core/monitoring/monitoring_service.dart';
import 'package:campus_notify/features/beta_monitoring/presentation/pages/beta_monitoring_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MonitoringService', () {
    test('logBetaFeedback mengirim event dan parameter non-sensitif', () async {
      String? name;
      Map<String, Object>? params;
      final service = MonitoringService(
        logEvent: (n, p) async {
          name = n;
          params = p;
        },
      );

      final ok = await service.logBetaFeedback(screenName: 'home');

      expect(ok, isTrue);
      expect(name, MonitoringEvents.betaFeedbackSent);
      expect(params, {'screen_name': 'home'});
    });

    test('logBetaFeedback tidak melempar saat Analytics gagal', () async {
      final service = MonitoringService(
        logEvent: (_, _) async => throw StateError('Firebase belum aktif'),
      );

      expect(await service.logBetaFeedback(screenName: 'home'), isFalse);
    });

    test('recordTestNonFatal mengirim error non-fatal', () async {
      Object? error;
      bool? wasFatal;
      final service = MonitoringService(
        recordError: (e, s, {bool fatal = false}) async {
          error = e;
          wasFatal = fatal;
        },
      );

      expect(await service.recordTestNonFatal(), isTrue);
      expect(error, isA<Exception>());
      expect(wasFatal, isFalse);
    });

    test('recordTestNonFatal tidak melempar saat Crashlytics gagal', () async {
      final service = MonitoringService(
        recordError: (e, s, {bool fatal = false}) async =>
            throw StateError('Firebase belum aktif'),
      );

      expect(await service.recordTestNonFatal(), isFalse);
    });
  });

  group('BetaMonitoringPage', () {
    testWidgets('menampilkan status setelah event dikirim', (tester) async {
      final service = MonitoringService(logEvent: (_, _) async {});
      await tester.pumpWidget(
        MaterialApp(home: BetaMonitoringPage(service: service)),
      );

      expect(find.text('Belum ada aksi.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('send_analytics_event')));
      await tester.pump();

      expect(
        find.text('Event ${MonitoringEvents.betaFeedbackSent} terkirim.'),
        findsOneWidget,
      );
    });

    testWidgets('menampilkan pesan gagal tanpa crash', (tester) async {
      final service = MonitoringService(
        recordError: (e, s, {bool fatal = false}) async =>
            throw StateError('x'),
      );
      await tester.pumpWidget(
        MaterialApp(home: BetaMonitoringPage(service: service)),
      );

      await tester.tap(find.byKey(const Key('send_non_fatal_error')));
      await tester.pump();

      expect(find.textContaining('gagal dikirim'), findsOneWidget);
    });
  });
}
