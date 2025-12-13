import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/report_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_reports_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import 'widgets/summary_card.dart';
import 'widgets/report_card.dart';
import 'widgets/empty_state.dart';
import 'widgets/error_state.dart';
import '../report/add_report_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final currentUser = auth.currentUser;
    final String userRole = currentUser?['role'] ?? 'warga';
    final reportsListAsync = ref.watch(dashboardReportsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.dashboardTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: reportsListAsync.when(
        loading: () => _buildLoadingState(),
        error: (error, stack) => ErrorState(error: error, ref: ref),
        data: (reports) =>
            _buildDashboardContent(context, reports, userRole, ref),
      ),
      floatingActionButton: _buildFloatingActionButton(userRole, context),
    );
  }

  Widget _buildFloatingActionButton(String userRole, BuildContext context) {
    if (userRole == 'admin') return const SizedBox.shrink();

    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddReportScreen()),
        );
      },
      label: const Text(AppStrings.fabLabel),
      icon: const Icon(Icons.add_a_photo),
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 20),
          Text(AppStrings.loading),
        ],
      ),
    );
  }

  Widget _buildDashboardContent(
    BuildContext context,
    List<ReportModel> reports,
    String userRole,
    WidgetRef ref,
  ) {
    final isAdmin = userRole == 'admin';
    final totalReports = reports.length;

    // DETEKSI DARK MODE
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        const SummaryCard(),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              // Badge Role
              Chip(
                avatar: CircleAvatar(
                  backgroundColor: isAdmin
                      ? AppColors.adminText
                      : AppColors.wargaText,
                  radius: 10,
                  child: Icon(
                    isAdmin ? Icons.admin_panel_settings : Icons.person,
                    size: 12,
                    color: AppColors.white,
                  ),
                ),
                label: Text(
                  isAdmin ? AppStrings.roleAdmin : AppStrings.roleWarga,
                  style: TextStyle(
                    color: isAdmin ? AppColors.adminText : AppColors.wargaText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: isAdmin
                    ? AppColors.adminBg
                    : AppColors.wargaBg,
                side: BorderSide.none,
              ),

              const SizedBox(width: 8),

              // --- BADGE TOTAL ---
              Chip(
                label: Text(
                  '${AppStrings.totalLabel} $totalReports',
                  style: TextStyle(
                    color: isDark ? AppColors.white : AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: isDark ? Colors.grey[800] : AppColors.grey100,
                side: BorderSide.none,
              ),

              const Spacer(),

              Text(
                isAdmin ? AppStrings.tabAllReports : AppStrings.tabMyReports,
                style: TextStyle(
                  fontSize: 12,
                  color: isAdmin
                      ? (isDark ? AppColors.primaryLight : AppColors.primary)
                      : (isDark
                            ? AppColors.secondaryLight
                            : AppColors.secondary),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(dashboardReportsProvider);
              await Future.delayed(const Duration(seconds: 1));
            },
            child: reports.isEmpty
                ? EmptyState(isAdmin: isAdmin)
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: reports.length,
                    itemBuilder: (context, index) {
                      return ReportCard(
                        report: reports[index],
                        isAdmin: isAdmin,
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
