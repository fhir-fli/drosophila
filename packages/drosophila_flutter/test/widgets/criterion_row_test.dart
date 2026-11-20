import 'package:drosophila_core/drosophila_core.dart';
import 'package:drosophila_flutter/drosophila_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('CriterionRow', () {
    testWidgets('shows criterion text', (tester) async {
      const result = CriterionMatchResult(
        criterion: StructuredCriterion(
          rawText: 'Age >= 18 years',
          category: CriterionCategory.demographics,
          isExclusion: false,
        ),
        verdict: MatchVerdict.met,
        patientValue: '52',
        reason: 'Age 52 meets minimum 18',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CriterionRow(result: result)),
        ),
      );

      expect(find.text('Age >= 18 years'), findsOneWidget);
    });

    testWidgets('shows patient value and reason', (tester) async {
      const result = CriterionMatchResult(
        criterion: StructuredCriterion(
          rawText: 'ECOG 0-2',
          category: CriterionCategory.performanceStatus,
          isExclusion: false,
        ),
        verdict: MatchVerdict.met,
        patientValue: 'ECOG 1',
        reason: 'Score 1 within range 0-2',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CriterionRow(result: result)),
        ),
      );

      expect(find.textContaining('Patient: ECOG 1'), findsOneWidget);
      expect(find.textContaining('Score 1 within range 0-2'), findsOneWidget);
    });

    testWidgets('shows check icon for met', (tester) async {
      const result = CriterionMatchResult(
        criterion: StructuredCriterion(
          rawText: 'Age >= 18',
          category: CriterionCategory.demographics,
          isExclusion: false,
        ),
        verdict: MatchVerdict.met,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CriterionRow(result: result)),
        ),
      );

      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('shows cancel icon for notMet', (tester) async {
      const result = CriterionMatchResult(
        criterion: StructuredCriterion(
          rawText: 'Age < 75',
          category: CriterionCategory.demographics,
          isExclusion: false,
        ),
        verdict: MatchVerdict.notMet,
        patientValue: '80',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CriterionRow(result: result)),
        ),
      );

      expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
    });

    testWidgets('shows help icon for indeterminate', (tester) async {
      const result = CriterionMatchResult(
        criterion: StructuredCriterion(
          rawText: 'No prior autoimmune disease',
          category: CriterionCategory.comorbidities,
          isExclusion: true,
        ),
        verdict: MatchVerdict.indeterminate,
        reason: 'No data in chart',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CriterionRow(result: result)),
        ),
      );

      expect(find.byIcon(Icons.help_rounded), findsOneWidget);
    });
  });
}
