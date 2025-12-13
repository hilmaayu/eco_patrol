import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final isCompleted = status == 'selesai';

    final Color color = isCompleted ? AppColors.completed : AppColors.pending;
    final Color bgColor = isCompleted
        ? AppColors.primarySubtle
        : AppColors.pendingSubtle;
    final Color borderColor = isCompleted
        ? AppColors.primaryLight
        : AppColors.pendingBorder;
    final IconData icon = isCompleted
        ? Icons.check_circle
        : Icons.pending_actions;
    final String text = isCompleted
        ? AppStrings.statusCompleted
        : AppStrings.statusPending;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
