import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/reports_provider.dart';
import '../../../../core/constants/app_colors.dart';

class SummaryCard extends ConsumerWidget {
  const SummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(reportsSummaryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(16),
      // Background Kartu Gelap/Terang
      color: isDark ? AppColors.surfaceDark : AppColors.white,
      surfaceTintColor: isDark ? AppColors.surfaceDark : AppColors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              'Total',
              '${summary['total'] ?? 0}',
              AppColors.secondary,
              Icons.list_alt,
              isDark,
            ),
            _buildStatItem(
              'Selesai',
              '${summary['completed'] ?? 0}',
              AppColors.completed,
              Icons.check_circle,
              isDark,
            ),
            _buildStatItem(
              'Pending',
              '${summary['pending'] ?? 0}',
              AppColors.pending,
              Icons.pending,
              isDark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String title,
    String value,
    Color color,
    IconData icon,
    bool isDark,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.grey400 : AppColors.textGrey,
          ),
        ),
      ],
    );
  }
}
