import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/telemetry_service.dart';

const String betaVersionName = '1.1.0+21';
const String firebaseProjectId = 'week-6-82079';

class BetaHomePage extends StatefulWidget {
  const BetaHomePage({super.key, required this.telemetry});

  final TelemetryService telemetry;

  @override
  State<BetaHomePage> createState() => _BetaHomePageState();
}

class _BetaHomePageState extends State<BetaHomePage> {
  final Map<String, bool> _checklist = <String, bool>{
    'startup_ok': true,
    'analytics_verified': false,
    'crashlytics_verified': false,
  };

  final Map<String, String> _checklistLabels = const <String, String>{
    'startup_ok': 'Startup release build berjalan lancar',
    'analytics_verified': 'Event Analytics non-sensitif terkirim',
    'crashlytics_verified': 'Error non-fatal Crashlytics tercatat',
  };

  final List<TelemetryRecord> _history = <TelemetryRecord>[];
  String _selectedCategory = 'alur_fitur';
  bool _isBusy = false;

  String get _buildModeLabel {
    if (kReleaseMode) {
      return 'Release';
    }
    if (kProfileMode) {
      return 'Profile';
    }
    return 'Debug';
  }

  Future<void> _toggleChecklist(String key, bool value) async {
    setState(() {
      _checklist[key] = value;
    });
    final record = await widget.telemetry.logChecklistToggled(
      itemKey: key,
      completed: value,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _history.insert(0, record);
    });
  }

  Future<void> _sendFeedbackEvent() async {
    setState(() {
      _isBusy = true;
    });
    try {
      final record = await widget.telemetry.logBetaFeedbackSent(
        screenName: 'home',
        category: _selectedCategory,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _checklist['analytics_verified'] = true;
        _history.insert(0, record);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _triggerNonFatalError() async {
    setState(() {
      _isBusy = true;
    });
    try {
      final record = await widget.telemetry.recordNonFatalError(
        error: StateError(
          'Simulasi error non-fatal kandidat beta v$betaVersionName',
        ),
        stackTrace: StackTrace.current,
        reason: 'verifikasi_crashlytics_beta',
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _checklist['crashlytics_verified'] = true;
        _history.insert(0, record);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = _checklist.values.where((value) => value).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Notify Beta'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Chip(
                key: const Key('mode-chip'),
                label: Text('$_buildModeLabel v$betaVersionName'),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status Kandidat Rilis',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text('Versi build: $betaVersionName'),
                    Text(
                      'Firebase: $firebaseProjectId (${widget.telemetry.firebaseEnabled ? "Aktif" : "Mode Uji Lokal"})',
                      key: const Key('firebase-status-text'),
                    ),
                    Text(
                      'Checklist beta: $completed/${_checklist.length} selesai',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Checklist Verifikasi Internal',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    for (final entry in _checklistLabels.entries)
                      CheckboxListTile(
                        key: Key('checklist-${entry.key}'),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(entry.value),
                        value: _checklist[entry.key] ?? false,
                        onChanged: (value) {
                          if (value != null) {
                            _toggleChecklist(entry.key, value);
                          }
                        },
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Uji Telemetry Non-Sensitif',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const <ButtonSegment<String>>[
                        ButtonSegment<String>(
                          value: 'alur_fitur',
                          label: Text('Fitur'),
                        ),
                        ButtonSegment<String>(
                          value: 'performa',
                          label: Text('Performa'),
                        ),
                        ButtonSegment<String>(
                          value: 'tampilan',
                          label: Text('UI'),
                        ),
                      ],
                      selected: <String>{_selectedCategory},
                      onSelectionChanged: (selection) {
                        setState(() {
                          _selectedCategory = selection.first;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const Key('send-feedback-button'),
                      onPressed: _isBusy ? null : _sendFeedbackEvent,
                      icon: const Icon(Icons.analytics_outlined),
                      label: const Text('Kirim Event beta_feedback_sent'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const Key('trigger-nonfatal-button'),
                      onPressed: _isBusy ? null : _triggerNonFatalError,
                      icon: const Icon(Icons.bug_report_outlined),
                      label: const Text('Kirim Error Non-Fatal Crashlytics'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Log Telemetry Tersanitasi (${_history.length})',
                      key: const Key('telemetry-log-title'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (_history.isEmpty)
                      const Text(
                        'Belum ada event dikirim. Tekan tombol uji di atas.',
                        key: Key('empty-telemetry-text'),
                      )
                    else
                      for (final item in _history.take(5))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '[${item.channel}] ${item.name}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(item.summary),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
