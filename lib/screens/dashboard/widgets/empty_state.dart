import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';

class EmptyState extends StatelessWidget {
  final bool isAdmin;

  const EmptyState({super.key, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isAdmin ? Icons.admin_panel_settings : Icons.dashboard_customize,
            size: 80,
            color: AppColors.grey300,
          ),
          const SizedBox(height: 20),
          Text(
            isAdmin ? AppStrings.emptyTitleAdmin : AppStrings.emptyTitleWarga,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              isAdmin ? AppStrings.emptyAdmin : AppStrings.emptyWarga,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textGrey),
            ),
          ),
        ],
      ),
    );
  }
}
