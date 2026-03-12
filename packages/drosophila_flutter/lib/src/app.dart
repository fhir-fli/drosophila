import 'package:drosophila_core/drosophila_core.dart';
import 'package:flutter/material.dart';

import 'package:drosophila_flutter/src/screens/trial_list_screen.dart';
import 'package:drosophila_flutter/src/theme/drosophila_theme.dart';

/// Root widget for the Drosophila SMART on FHIR app.
///
/// Expects to receive a [PatientProfile] and a condition search term
/// (typically the patient's primary cancer type). Handles trial fetching,
/// matching, and displays results.
class DrosophilaApp extends StatelessWidget {
  const DrosophilaApp({
    required this.patient,
    required this.condition,
    this.patientName = 'Patient',
    this.session,
    super.key,
  });

  final PatientProfile patient;
  final String condition;
  final String patientName;
  final MatchingSession? session;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Drosophila',
      debugShowCheckedModeBanner: false,
      theme: drosophilaTheme(),
      home: _DrosophilaHome(
        patient: patient,
        condition: condition,
        patientName: patientName,
        session: session,
      ),
    );
  }
}

class _DrosophilaHome extends StatefulWidget {
  const _DrosophilaHome({
    required this.patient,
    required this.condition,
    required this.patientName,
    this.session,
  });

  final PatientProfile patient;
  final String condition;
  final String patientName;
  final MatchingSession? session;

  @override
  State<_DrosophilaHome> createState() => _DrosophilaHomeState();
}

class _DrosophilaHomeState extends State<_DrosophilaHome> {
  late final MatchingSession _session;
  List<TrialMatchResult>? _results;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _session = widget.session ?? MatchingSession.create();
    _loadTrials();
  }

  Future<void> _loadTrials() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _session.searchTrials(
        condition: widget.condition,
        pageSize: 20,
      );
      final results = _session.matchPatient(widget.patient);
      setState(() {
        _results = results;
        _loading = false;
      });
    } on Exception catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Trial Matches'),
        ),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text(
                'Searching ClinicalTrials.gov...',
                style: TextStyle(color: DrosophilaColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Trial Matches'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: DrosophilaColors.notMet,
                ),
                const SizedBox(height: 12),
                Text(
                  'Failed to load trials',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: DrosophilaColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _loadTrials,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return TrialListScreen(
      results: _results!,
      patientName: widget.patientName,
      onRefresh: _loadTrials,
    );
  }
}
