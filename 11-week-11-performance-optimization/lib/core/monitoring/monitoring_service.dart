import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Nama event Analytics yang dipakai aplikasi.
///
/// Hanya aksi non-sensitif. Jangan pernah mengirim isi form, email, token,
/// atau pengenal pribadi sebagai parameter.
abstract final class MonitoringEvents {
  /// Dikirim saat tester menekan tombol uji pada halaman Beta Monitoring.
  /// Parameter: `screen_name` (nama layar, bukan data pengguna).
  static const betaFeedbackSent = 'beta_feedback_sent';
}

typedef LogEventFn = Future<void> Function(
  String name,
  Map<String, Object> parameters,
);

typedef RecordErrorFn = Future<void> Function(
  Object error,
  StackTrace? stack, {
  bool fatal,
});

/// Pembungkus tipis Crashlytics dan Analytics agar mudah diuji.
///
/// Kegagalan pemanggilan ditelan: monitoring tidak boleh membuat aplikasi
/// crash (mis. di desktop atau saat Firebase belum diinisialisasi).
class MonitoringService {
  MonitoringService({LogEventFn? logEvent, RecordErrorFn? recordError})
    : _logEvent = logEvent ?? _defaultLogEvent,
      _recordError = recordError ?? _defaultRecordError;

  final LogEventFn _logEvent;
  final RecordErrorFn _recordError;

  static Future<void> _defaultLogEvent(
    String name,
    Map<String, Object> parameters,
  ) => FirebaseAnalytics.instance.logEvent(name: name, parameters: parameters);

  static Future<void> _defaultRecordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) => FirebaseCrashlytics.instance.recordError(error, stack, fatal: fatal);

  /// Pasang penangan error global. Panggil setelah `Firebase.initializeApp()`.
  void installErrorHandlers() {
    // Crashlytics tidak mendukung web; jangan memasang handler di sana.
    if (kIsWeb) return;
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  /// Kirim event feedback beta (non-sensitif).
  Future<bool> logBetaFeedback({required String screenName}) async {
    try {
      await _logEvent(MonitoringEvents.betaFeedbackSent, {
        'screen_name': screenName,
      });
      return true;
    } catch (error) {
      debugPrint('Analytics gagal: $error');
      return false;
    }
  }

  /// Kirim error non-fatal buatan untuk memverifikasi Crashlytics.
  Future<bool> recordTestNonFatal() async {
    try {
      await _recordError(
        Exception('Beta test: error non-fatal buatan (aman diabaikan)'),
        StackTrace.current,
        fatal: false,
      );
      return true;
    } catch (error) {
      debugPrint('Crashlytics gagal: $error');
      return false;
    }
  }
}
