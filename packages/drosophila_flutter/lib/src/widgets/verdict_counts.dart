import 'package:drosophila_flutter/src/theme/drosophila_theme.dart';
import 'package:material_ui/material_ui.dart';

class VerdictCounts extends StatelessWidget {
  const VerdictCounts({
    required this.met,
    required this.notMet,
    required this.indeterminate,
    super.key,
  });

  final int met;
  final int notMet;
  final int indeterminate;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CountChip(
          icon: Icons.check_circle_rounded,
          count: met,
          color: DrosophilaColors.met,
        ),
        const SizedBox(width: 12),
        _CountChip(
          icon: Icons.cancel_rounded,
          count: notMet,
          color: DrosophilaColors.notMet,
        ),
        const SizedBox(width: 12),
        _CountChip(
          icon: Icons.help_rounded,
          count: indeterminate,
          color: DrosophilaColors.indeterminate,
        ),
      ],
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({
    required this.icon,
    required this.count,
    required this.color,
  });

  final IconData icon;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 3),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
