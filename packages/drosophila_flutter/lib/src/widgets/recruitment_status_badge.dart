import 'package:material_ui/material_ui.dart';

/// A color-coded badge showing a trial's recruitment status.
class RecruitmentStatusBadge extends StatelessWidget {
  const RecruitmentStatusBadge({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (color, background) = _colors(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  static (Color, Color) _colors(String status) {
    final normalized = status.toLowerCase().trim();
    if (normalized == 'recruiting') {
      return (const Color(0xFF2E7D5B), const Color(0xFFE8F5EE));
    }
    if (normalized == 'not yet recruiting') {
      return (const Color(0xFF1565C0), const Color(0xFFE3F2FD));
    }
    if (normalized == 'enrolling by invitation') {
      return (const Color(0xFFE8A317), const Color(0xFFFFF8E1));
    }
    if (normalized == 'active not recruiting') {
      return (const Color(0xFF5F6673), const Color(0xFFF0F1F3));
    }
    // Completed, terminated, withdrawn, suspended, unknown
    return (const Color(0xFF5F6673), const Color(0xFFF0F1F3));
  }
}
