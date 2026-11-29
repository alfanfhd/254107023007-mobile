import 'package:flutter/material.dart';

import '../../../../core/monitoring/monitoring_service.dart';

/// Halaman uji telemetry untuk tester beta.
///
/// Hanya memicu event dan error buatan yang non-sensitif. Crash fatal sengaja
/// tidak disediakan; uji fatal mengikuti panduan resmi Crashlytics di
/// perangkat uji.
class BetaMonitoringPage extends StatefulWidget {
  const BetaMonitoringPage({super.key, this.service});

  final MonitoringService? service;

  @override
  State<BetaMonitoringPage> createState() => _BetaMonitoringPageState();
}

class _BetaMonitoringPageState extends State<BetaMonitoringPage> {
  late final MonitoringService _service = widget.service ?? MonitoringService();
  String _status = 'Belum ada aksi.';

  Future<void> _sendEvent() async {
    final ok = await _service.logBetaFeedback(screenName: 'beta_monitoring');
    if (!mounted) return;
    setState(() {
      _status = ok
          ? 'Event ${MonitoringEvents.betaFeedbackSent} terkirim.'
          : 'Event gagal dikirim (Firebase belum aktif di perangkat ini).';
    });
  }

  Future<void> _sendNonFatal() async {
    final ok = await _service.recordTestNonFatal();
    if (!mounted) return;
    setState(() {
      _status = ok
          ? 'Error non-fatal uji terkirim ke Crashlytics.'
          : 'Error gagal dikirim (Firebase belum aktif di perangkat ini).';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beta Monitoring')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Halaman ini hanya untuk tester beta. Tidak ada data pribadi '
              'yang dikirim.',
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('send_analytics_event'),
              onPressed: _sendEvent,
              icon: const Icon(Icons.analytics_outlined),
              label: const Text('Kirim event Analytics uji'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('send_non_fatal_error'),
              onPressed: _sendNonFatal,
              icon: const Icon(Icons.bug_report_outlined),
              label: const Text('Kirim error non-fatal uji'),
            ),
            const SizedBox(height: 24),
            Text(_status, key: const Key('monitoring_status')),
          ],
        ),
      ),
    );
  }
}
