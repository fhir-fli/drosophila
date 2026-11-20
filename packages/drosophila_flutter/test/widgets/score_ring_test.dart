import 'package:drosophila_flutter/drosophila_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ScoreRing', () {
    testWidgets('displays percentage', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ScoreRing(score: 0.85))),
      );

      expect(find.text('85%'), findsOneWidget);
    });

    testWidgets('rounds percentage', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ScoreRing(score: 0.333))),
      );

      expect(find.text('33%'), findsOneWidget);
    });

    testWidgets('shows 0% for zero score', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ScoreRing(score: 0))),
      );

      expect(find.text('0%'), findsOneWidget);
    });

    testWidgets('shows 100% for perfect score', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ScoreRing(score: 1))),
      );

      expect(find.text('100%'), findsOneWidget);
    });
  });
}
