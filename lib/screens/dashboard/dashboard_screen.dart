// lib/screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/report_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_reports_provider.dart';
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

    // AMBIL ROLE LANGSUNG DARI SINI
    final String userRole = currentUser?['role'] ?? 'warga';

    final reportsListAsync = ref.watch(dashboardReportsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard Eco Patrol"),
        backgroundColor: Colors.green[100],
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
      // Logic body disederhanakan, tidak perlu userRoleAsync.when
      body: reportsListAsync.when(
        loading: () => _buildLoadingState(),
        error: (error, stack) => ErrorState(error: error, ref: ref),
        data: (reports) {
          return _buildDashboardContent(
            context,
            reports,
            userRole, // Kirim string role langsung
            currentUser?['uid'] ?? '',
            ref,
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButton(userRole, context),
    );
  }

  // Ubah parameter jadi String biasa
  Widget _buildFloatingActionButton(String userRole, BuildContext context) {
    if (userRole == 'admin') {
      return const SizedBox.shrink();
    }

    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddReportScreen()),
        );
      },
      label: const Text('Lapor Sampah'),
      icon: const Icon(Icons.add_a_photo),
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 20),
          Text("Memuat data..."),
        ],
      ),
    );
  }

  Widget _buildDashboardContent(
    BuildContext context,
    List<ReportModel> reports,
    String userRole,
    String currentUserId,
    WidgetRef ref,
  ) {
    final isAdmin = userRole == 'admin';
    final filteredReports = reports;

    final totalReports = filteredReports.length;

    return Column(
      children: [
        // Summary statistik
        const SummaryCard(),

        // Header chip role + total
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Chip(
                avatar: CircleAvatar(
                  backgroundColor: isAdmin ? Colors.green : Colors.blue,
                  radius: 10,
                  child: Icon(
                    isAdmin ? Icons.admin_panel_settings : Icons.person,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
                label: Text(
                  isAdmin ? 'Admin' : 'Warga',
                  style: TextStyle(
                    color: isAdmin ? Colors.green : Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: isAdmin ? Colors.green[50] : Colors.blue[50],
              ),
              const SizedBox(width: 8),
              Chip(
                label: Text('Total: $totalReports'),
                backgroundColor: Colors.grey[100],
              ),
              const Spacer(),
              Text(
                isAdmin ? 'Semua Laporan' : 'Laporan Saya',
                style: TextStyle(
                  fontSize: 12,
                  color: isAdmin ? Colors.green : Colors.blue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        // Daftar laporan atau empty state
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(dashboardReportsProvider);
              await Future.delayed(const Duration(seconds: 1));
            },
            child: filteredReports.isEmpty
                ? EmptyState(isAdmin: isAdmin)
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: filteredReports.length,
                    itemBuilder: (context, index) {
                      return ReportCard(
                        report: filteredReports[index],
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
