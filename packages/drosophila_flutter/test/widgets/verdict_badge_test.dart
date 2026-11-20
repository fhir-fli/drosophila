import 'package:drosophila_core/drosophila_core.dart';
import 'package:drosophila_flutter/drosophila_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('VerdictBadge', () {
    testWidgets('shows Met for met verdict', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: VerdictBadge(verdict: MatchVerdict.met)),
        ),
      );

      expect(find.text('Met'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('shows Not met for notMet verdict', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: VerdictBadge(verdict: MatchVerdict.notMet)),
        ),
      );

      expect(find.text('Not met'), findsOneWidget);
      expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
    });

    testWidgets('shows Unknown for indeterminate verdict', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: VerdictBadge(verdict: MatchVerdict.indeterminate),
          ),
        ),
      );

      expect(find.text('Unknown'), findsOneWidget);
      expect(find.byIcon(Icons.help_rounded), findsOneWidget);
    });
  });
}
