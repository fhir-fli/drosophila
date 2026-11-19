import 'package:drosophila_flutter/drosophila_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: drosophilaTheme(),
      home: Scaffold(body: child),
    );
  }

  group('RecruitmentStatusBadge', () {
    testWidgets('displays status text', (tester) async {
      await tester.pumpWidget(
        wrap(const RecruitmentStatusBadge(status: 'Recruiting')),
      );
      expect(find.text('Recruiting'), findsOneWidget);
    });

    testWidgets('uses green for Recruiting', (tester) async {
      await tester.pumpWidget(
        wrap(const RecruitmentStatusBadge(status: 'Recruiting')),
      );
      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, const Color(0xFFE8F5EE));
    });

    testWidgets('uses blue for Not Yet Recruiting', (tester) async {
      await tester.pumpWidget(
        wrap(const RecruitmentStatusBadge(status: 'Not Yet Recruiting')),
      );
      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, const Color(0xFFE3F2FD));
    });

    testWidgets('uses amber for Enrolling By Invitation', (tester) async {
      await tester.pumpWidget(
        wrap(
          const RecruitmentStatusBadge(status: 'Enrolling By Invitation'),
        ),
      );
      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, const Color(0xFFFFF8E1));
    });

    testWidgets('uses gray for Active Not Recruiting', (tester) async {
      await tester.pumpWidget(
        wrap(
          const RecruitmentStatusBadge(status: 'Active Not Recruiting'),
        ),
      );
      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, const Color(0xFFF0F1F3));
    });

    testWidgets('uses gray for unknown statuses', (tester) async {
      await tester.pumpWidget(
        wrap(const RecruitmentStatusBadge(status: 'Completed')),
      );
      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, const Color(0xFFF0F1F3));
    });
  });
}
