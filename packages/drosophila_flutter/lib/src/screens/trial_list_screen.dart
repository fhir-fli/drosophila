import 'package:drosophila_core/drosophila_core.dart';
import 'package:drosophila_flutter/src/screens/trial_detail_screen.dart';
import 'package:drosophila_flutter/src/theme/drosophila_theme.dart';
import 'package:drosophila_flutter/src/widgets/trial_card.dart';
import 'package:material_ui/material_ui.dart';

enum TrialFilter { all, eligible, review }

class TrialListScreen extends StatefulWidget {
  const TrialListScreen({
    required this.results,
    required this.patientName,
    this.onRefresh,
    super.key,
  });

  final List<TrialMatchResult> results;
  final String patientName;
  final Future<void> Function()? onRefresh;

  @override
  State<TrialListScreen> createState() => _TrialListScreenState();
}

class _TrialListScreenState extends State<TrialListScreen> {
  TrialFilter _filter = TrialFilter.all;

  List<TrialMatchResult> get _filtered {
    // Never show trials that are fully disqualified (score == 0 with notMet)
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

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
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
      body: Column(
        children: [
          // Filter bar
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

          // Results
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
      ),
    );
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
