import 'dart:async';

import 'package:drosophila_core/drosophila_core.dart';
import 'package:drosophila_flutter/drosophila_flutter.dart';
import 'package:drosophila_web_demo/sample_data.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const DrosophilaWebDemo());
}

/// Web demo that supports two modes:
///
/// 1. **Demo mode** (default): Uses sample patient data and fetches
///    real trials from ClinicalTrials.gov. No auth required.
///
/// 2. **SMART launch mode**: If URL contains `?iss=...&launch=...`,
///    performs EHR launch with real patient data.
class DrosophilaWebDemo extends StatelessWidget {
  const DrosophilaWebDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Drosophila — Clinical Trial Matcher',
      debugShowCheckedModeBanner: false,
      theme: drosophilaTheme(),
      home: const _DemoLauncher(),
    );
  }
}

class _DemoLauncher extends StatefulWidget {
  const _DemoLauncher();

  @override
  State<_DemoLauncher> createState() => _DemoLauncherState();
}

class _DemoLauncherState extends State<_DemoLauncher> {
  String? _selectedPatient;
  bool _launched = false;

  @override
  Widget build(BuildContext context) {
    if (_launched && _selectedPatient != null) {
      final patient = samplePatients[_selectedPatient]!;
      final condition = patient.primaryCancerCondition?.display ?? 'cancer';

      return _DemoMatchingScreen(
        patient: patient,
        patientName: _selectedPatient!,
        condition: condition,
        onBack: () => setState(() => _launched = false),
      );
    }

    return _PatientPicker(
      onSelect: (name) => setState(() {
        _selectedPatient = name;
        _launched = true;
      }),
    );
  }
}

class _PatientPicker extends StatelessWidget {
  const _PatientPicker({required this.onSelect});

  final void Function(String) onSelect;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.science_outlined,
                  size: 56,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Drosophila',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Clinical Trial Matcher',
                  style: TextStyle(
                    fontSize: 16,
                    color: DrosophilaColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Select a sample patient to see matched trials from '
                  'ClinicalTrials.gov',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: DrosophilaColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),
                ...samplePatients.entries.map(
                  (entry) => _PatientOption(
                    name: entry.key,
                    profile: entry.value,
                    onTap: () => onSelect(entry.key),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PatientOption extends StatelessWidget {
  const _PatientOption({
    required this.name,
    required this.profile,
    required this.onTap,
  });

  final String name;
  final PatientProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cancer = profile.primaryCancerCondition?.display ?? 'Cancer';
    final stage = profile.staging.firstOrNull?.stage ?? '';
    final biomarkers = profile.biomarkers
        .where((b) => b.status != null)
        .map((b) => '${b.name} ${b.status}')
        .take(3)
        .join(', ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  name[0],
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: DrosophilaColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$cancer  |  $stage  |  '
                      'Age ${profile.age}  |  '
                      'ECOG ${profile.performanceStatus?.score ?? "?"}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: DrosophilaColors.textSecondary,
                      ),
                    ),
                    if (biomarkers.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        biomarkers,
                        style: const TextStyle(
                          fontSize: 12,
                          color: DrosophilaColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: DrosophilaColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoMatchingScreen extends StatefulWidget {
  const _DemoMatchingScreen({
    required this.patient,
    required this.patientName,
    required this.condition,
    required this.onBack,
  });

  final PatientProfile patient;
  final String patientName;
  final String condition;
  final VoidCallback onBack;

  @override
  State<_DemoMatchingScreen> createState() => _DemoMatchingScreenState();
}

class _DemoMatchingScreenState extends State<_DemoMatchingScreen> {
  late final MatchingSession _session;
  // Nullable on purpose, not late: null means the results have not
  // arrived, which the build reads. `late` would turn that state into a
  // LateInitializationError on the first frame.
  // ignore: use_late_for_private_fields_and_variables
  List<TrialMatchResult>? _results;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _session = MatchingSession.create();
    // initState cannot await; the load reports its outcome into state.
    unawaited(_loadTrials());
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
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: widget.onBack,
          ),
          title: const Text('Trial Matches'),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Searching ClinicalTrials.gov for '
                '${widget.condition} trials...',
                style: const TextStyle(
                  color: DrosophilaColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: widget.onBack,
          ),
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

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trial Matches',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            Text(
              widget.patientName,
              style: const TextStyle(
                fontSize: 13,
                color: DrosophilaColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: _TrialResultsBody(
        results: _results!,
        patientName: widget.patientName,
      ),
    );
  }
}

class _TrialResultsBody extends StatefulWidget {
  const _TrialResultsBody({
    required this.results,
    required this.patientName,
  });

  final List<TrialMatchResult> results;
  final String patientName;

  @override
  State<_TrialResultsBody> createState() => _TrialResultsBodyState();
}

class _TrialResultsBodyState extends State<_TrialResultsBody> {
  TrialFilter _filter = TrialFilter.all;

  List<TrialMatchResult> get _filtered {
    final viable = widget.results
        .where((r) => r.verdict != MatchVerdict.notMet)
        .toList();

    return switch (_filter) {
      TrialFilter.all => viable,
      TrialFilter.eligible =>
        viable.where((r) => r.verdict == MatchVerdict.met).toList(),
      TrialFilter.review =>
        viable.where((r) => r.verdict == MatchVerdict.indeterminate).toList(),
    };
  }

  int _countFor(TrialFilter filter) {
    final viable = widget.results.where(
      (r) => r.verdict != MatchVerdict.notMet,
    );
    return switch (filter) {
      TrialFilter.all => viable.length,
      TrialFilter.eligible =>
        viable.where((r) => r.verdict == MatchVerdict.met).length,
      TrialFilter.review =>
        viable.where((r) => r.verdict == MatchVerdict.indeterminate).length,
    };
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              _FilterChip(
                label: 'All (${_countFor(TrialFilter.all)})',
                selected: _filter == TrialFilter.all,
                onTap: () => setState(() => _filter = TrialFilter.all),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Likely eligible (${_countFor(TrialFilter.eligible)})',
                selected: _filter == TrialFilter.eligible,
                onTap: () => setState(() => _filter = TrialFilter.eligible),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Needs review (${_countFor(TrialFilter.review)})',
                selected: _filter == TrialFilter.review,
                onTap: () => setState(() => _filter = TrialFilter.review),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.science_outlined,
                        size: 48,
                        color: DrosophilaColors.textSecondary.withValues(
                          alpha: 0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No matching trials',
                        style: TextStyle(
                          fontSize: 16,
                          color: DrosophilaColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final result = filtered[index];
                    return TrialCard(
                      result: result,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TrialDetailScreen(result: result),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? scheme.primary : DrosophilaColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected
                ? scheme.onPrimaryContainer
                : DrosophilaColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
