import 'package:drosophila_core/drosophila_core.dart';
import 'package:drosophila_flutter/drosophila_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

TrialMatchResult _makeResult({
  String nctId = 'NCT12345678',
  String title = 'Test Trial',
  String? phase = 'Phase 3',
  double score = 0.85,
  MatchVerdict verdict = MatchVerdict.indeterminate,
  int metCount = 8,
  int notMetCount = 0,
  int indeterminateCount = 3,
}) {
  final criterionResults = <CriterionMatchResult>[
    ...List.generate(
      metCount,
      (i) => CriterionMatchResult(
        criterion: StructuredCriterion(
          rawText: 'Met criterion $i',
          category: CriterionCategory.demographics,
          isExclusion: false,
        ),
        verdict: MatchVerdict.met,
      ),
    ),
    ...List.generate(
      notMetCount,
      (i) => CriterionMatchResult(
        criterion: StructuredCriterion(
          rawText: 'Not met criterion $i',
          category: CriterionCategory.demographics,
          isExclusion: false,
        ),
        verdict: MatchVerdict.notMet,
      ),
    ),
    ...List.generate(
      indeterminateCount,
      (i) => CriterionMatchResult(
        criterion: StructuredCriterion(
          rawText: 'Indeterminate criterion $i',
          category: CriterionCategory.other,
          isExclusion: false,
        ),
        verdict: MatchVerdict.indeterminate,
      ),
    ),
  ];

  return TrialMatchResult(
    trial: TrialModel(
      nctId: nctId,
      title: title,
      phase: phase,
      status: 'Recruiting',
    ),
    criterionResults: criterionResults,
    score: score,
    verdict: verdict,
  );
}

void main() {
  group('TrialCard', () {
    testWidgets('shows NCT ID', (tester) async {
      final result = _makeResult(nctId: 'NCT99887766');

      await tester.pumpWidget(
        MaterialApp(
          theme: drosophilaTheme(),
          home: Scaffold(
            body: TrialCard(result: result, onTap: () {}),
          ),
        ),
      );

      expect(find.text('NCT99887766'), findsOneWidget);
    });

    testWidgets('shows trial title', (tester) async {
      final result = _makeResult(title: 'Pembrolizumab in NSCLC');

      await tester.pumpWidget(
        MaterialApp(
          theme: drosophilaTheme(),
          home: Scaffold(
            body: TrialCard(result: result, onTap: () {}),
          ),
        ),
      );

      expect(find.text('Pembrolizumab in NSCLC'), findsOneWidget);
    });

    testWidgets('shows phase badge', (tester) async {
      final result = _makeResult(phase: 'Phase 2');

      await tester.pumpWidget(
        MaterialApp(
          theme: drosophilaTheme(),
          home: Scaffold(
            body: TrialCard(result: result, onTap: () {}),
          ),
        ),
      );

      expect(find.text('Phase 2'), findsOneWidget);
    });

    testWidgets('shows score ring', (tester) async {
      final result = _makeResult(score: 0.92);

      await tester.pumpWidget(
        MaterialApp(
          theme: drosophilaTheme(),
          home: Scaffold(
            body: TrialCard(result: result, onTap: () {}),
          ),
        ),
      );

      expect(find.text('92%'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      final result = _makeResult();

      await tester.pumpWidget(
        MaterialApp(
          theme: drosophilaTheme(),
          home: Scaffold(
            body: TrialCard(result: result, onTap: () => tapped = true),
          ),
        ),
      );

      await tester.tap(find.byType(TrialCard));
      expect(tapped, isTrue);
    });

    testWidgets('shows verdict counts', (tester) async {
      final result = _makeResult(
        metCount: 10,
        notMetCount: 2,
        indeterminateCount: 5,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: drosophilaTheme(),
          home: Scaffold(
            body: TrialCard(result: result, onTap: () {}),
          ),
        ),
      );

      expect(find.text('10'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });
  });
}
