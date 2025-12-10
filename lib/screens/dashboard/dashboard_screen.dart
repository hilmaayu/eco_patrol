import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/report_model.dart';
import '../../providers/reports_provider.dart';
import '../../providers/auth_provider.dart';
import '../dashboard/widgets/summary_card.dart';
import '../report/add_report_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final userRoleAsync = ref.watch(userRoleProvider);
    final currentUser = auth.currentUser;

    final AsyncValue<List<ReportModel>> reportsListAsync;

    final userRole =
        userRoleAsync.value;

    if (userRole == 'admin') {
      reportsListAsync = ref.watch(reportsProvider);
    } else if (userRole == 'warga') {
      reportsListAsync = ref.watch(myReportsProvider);
    } else {
      reportsListAsync = ref.watch(reportsProvider);
    }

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
      body: reportsListAsync.when(
        loading: () => _buildLoadingState(),
        error: (error, stack) => _buildErrorState(error, ref),
        data: (reports) {
          return userRoleAsync.when(
            loading: () => _buildLoadingState(),
            error: (error, _) => _buildErrorState(error, ref),
            data: (userRole) => _buildDashboardContent(
              context,
              reports,
              userRole,
              currentUser?.uid ?? '',
              ref,
            ),
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButton(userRoleAsync, context),
    );
  }

  Widget _buildFloatingActionButton(
    AsyncValue<String> userRoleAsync,
    BuildContext context,
  ) {
    return userRoleAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (error, _) => const SizedBox.shrink(),
      data: (userRole) {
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
      },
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

  Widget _buildErrorState(dynamic error, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, size: 50, color: Colors.red),
          const SizedBox(height: 20),
          const Text("Terjadi kesalahan"),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              error.toString(),
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              ref.invalidate(reportsProvider);
              ref.invalidate(userRoleProvider);
            },
            child: const Text("Coba Lagi"),
          ),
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
    List<ReportModel> filteredReports = reports;
    if (filteredReports.isEmpty) {
      return _buildEmptyState(context, isAdmin, ref);
    }

    return Column(
      children: [
        const SummaryCard(),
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
                label: Text('Total: ${filteredReports.length}'),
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

        // Daftar Laporan
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              if (isAdmin) {
                ref.invalidate(reportsProvider);
              } else {
                ref.invalidate(myReportsProvider);
              }
              await Future.delayed(const Duration(seconds: 1));
            },
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: filteredReports.length,
              itemBuilder: (context, index) {
                return _buildReportCard(
                  filteredReports[index],
                  context,
                  isAdmin,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isAdmin, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async {
        if (isAdmin) {
          ref.invalidate(reportsProvider);
        } else {
          ref.invalidate(myReportsProvider);
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.8,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isAdmin ? Icons.admin_panel_settings : Icons.dashboard,
                  size: 100,
                  color: Colors.green[300],
                ),
                const SizedBox(height: 20),
                Text(
                  isAdmin ? "Belum ada laporan" : "Belum ada laporan Anda",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    isAdmin
                        ? "Tunggu warga membuat laporan pertama"
                        : "Tekan tombol 'Lapor Sampah' di bawah untuk membuat laporan",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReportCard(
    ReportModel report,
    BuildContext context,
    bool isAdmin,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          _showReportDetail(context, report, isAdmin);
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildStatusBadge(report.status),
                  const Spacer(),
                  if (isAdmin)
                    const Icon(Icons.visibility, size: 16, color: Colors.grey),
                  // Menampilkan id untuk warga/admin
                  if (report.id != null)
                    Text(
                      'ID: ${report.id!.substring(0, 6)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                        fontFamily: 'monospace',
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Judul
              Text(
                report.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Deskripsi
              Text(
                report.description,
                style: TextStyle(color: Colors.grey[700], fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // Info lokasi dan waktu
              Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: Colors.green[700]!),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Lokasi: ${report.latitude.toStringAsFixed(4)}, ${report.longitude.toStringAsFixed(4)}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                  Icon(Icons.access_time, size: 14, color: Colors.grey[600]!),
                  const SizedBox(width: 4),
                  Text(
                    _formatTimeAgo(report.createdAt),
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),

              if (report.officerNote != null && report.officerNote!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.orange[100]!),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.note, size: 14, color: Colors.orange[800]),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Catatan: ${report.officerNote}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange[900],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final isCompleted = status == 'selesai';
    final Color color = isCompleted ? Colors.green : Colors.red;
    final icon = isCompleted ? Icons.check_circle : Icons.pending_actions;
    final text = isCompleted ? 'SELESAI' : 'PENDING';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha((255 * 0.15).round()),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withAlpha((255 * 0.3).round()),
          width: 1,
        ),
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

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 30) {
      return '${difference.inDays ~/ 30} bln lalu';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} hari lalu';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} mnt lalu';
    } else {
      return 'Baru saja';
    }
  }

  void _showReportDetail(
    BuildContext context,
    ReportModel report,
    bool isAdmin,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        children: [
                          _buildStatusBadge(report.status),
                          const Spacer(),
                          Text(
                            'ID: ${report.id?.substring(0, 8) ?? 'N/A'}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        report.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        report.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (report.imageUrl.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            report.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Text("Gagal memuat gambar."),
                          ),
                        ),
                      const SizedBox(height: 20),

                      if (report.officerNote != null &&
                          report.officerNote!.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.yellow[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Catatan Petugas:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                              Text(report.officerNote!),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),

                      // Tombol aksi untuk admin
                      if (isAdmin)
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 45),
                          ),
                          child: const Text('Tandai Selesai'),
                        ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
