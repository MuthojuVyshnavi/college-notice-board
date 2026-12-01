import 'package:flutter/material.dart';
import '../core/theme.dart';

class CategoryBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const CategoryBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  factory CategoryBadge.category(String category) => CategoryBadge(
        label: category,
        color: AppColors.categoryColor(category),
      );

  factory CategoryBadge.department(String department) =>
      CategoryBadge(label: department, color: AppColors.primary);

  factory CategoryBadge.urgent() => const CategoryBadge(
        label: 'Urgent',
        color: AppColors.urgent,
        icon: Icons.priority_high,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}