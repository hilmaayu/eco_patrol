// lib/screens/report/detail_report_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Hapus CachedNetworkImage, kita pakai native Image.network agar lebih ringan & kompatibel
import '../../models/report_model.dart';
import '../../providers/report_provider.dart';
import '../../core/utils/time_utils.dart';
// Import Widget Modular
import '../dashboard/widgets/status_badge.dart';
import '../dashboard/widgets/info_card.dart';
import '../dashboard/widgets/info_row.dart';
import 'edit_report_screen.dart';

class DetailScreen extends ConsumerWidget {
  final ReportModel report;
  final bool isAdmin;

  const DetailScreen({super.key, required this.report, required this.isAdmin});

  // --- LOGIKA HAPUS LAPORAN ---
  Future<void> _deleteReport(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus laporan ini? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ref.read(reportsActionProvider).deleteReport(report.id!);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Laporan berhasil dihapus!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menghapus laporan: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  // --- WIDGET GAMBAR (Versi Bersih Tanpa Proxy) ---
  Widget _buildNetworkImage(String url, {BoxFit fit = BoxFit.cover}) {
    return Image.network(
      url,
      fit: fit,
      // Gunakan loading builder bawaan
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: Colors.grey[200],
          child: const Center(child: CircularProgressIndicator()),
        );
      },
      // Gunakan error builder bawaan
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[200],
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.broken_image, size: 40, color: Colors.grey),
              SizedBox(height: 4),
              Text(
                "Gagal Load",
                style: TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showImageFullScreen(BuildContext context, String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              'Foto Laporan',
              style: TextStyle(color: Colors.white),
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              panEnabled: true,
              minScale: 0.5,
              maxScale: 4.0,
              child: _buildNetworkImage(imageUrl, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }

  Widget _imageCard({
    required BuildContext context,
    required String label,
    required String? imageUrl,
    required String emptyText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: imageUrl != null && imageUrl.isNotEmpty
                ? GestureDetector(
                    onTap: () => _showImageFullScreen(context, imageUrl),
                    child: _buildNetworkImage(imageUrl),
                  )
                : Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Center(child: Text(emptyText)),
                  ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPending = report.status == 'pending';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        backgroundColor: Colors.green[100],
        // Tombol delete sudah dipindah ke bawah
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50],
                border: Border(
                  bottom: BorderSide(color: Colors.green[200]!, width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge(status: report.status), // Widget Import
                      const Spacer(),
                      Text(
                        'ID: ${report.id?.substring(0, 8) ?? 'N/A'}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    report.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Deskripsi
                  const Text(
                    'Deskripsi Laporan',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    report.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[800],
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Foto Laporan
                  const Text(
                    'Foto Laporan / Hasil Pengerjaan',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _imageCard(
                    context: context,
                    label: 'Foto Sebelum (Pelapor)',
                    imageUrl: report.imageUrl,
                    emptyText: 'Belum ada foto pelapor',
                  ),
                  const SizedBox(height: 16),
                  _imageCard(
                    context: context,
                    label: 'Foto Sesudah (Petugas)',
                    imageUrl: report.completionImageUrl,
                    emptyText: 'Belum ada foto hasil pengerjaan',
                  ),
                  const SizedBox(height: 24),

                  // Lokasi
                  InfoCard(
                    icon: Icons.location_on,
                    iconColor: Colors.red,
                    title: 'Lokasi Laporan',
                    children: [
                      InfoRow(
                        label: 'Latitude',
                        value: report.latitude.toStringAsFixed(6),
                      ),
                      const SizedBox(height: 4),
                      InfoRow(
                        label: 'Longitude',
                        value: report.longitude.toStringAsFixed(6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Waktu Pelaporan
                  InfoCard(
                    icon: Icons.calendar_today,
                    iconColor: Colors.blue,
                    title: 'Waktu Pelaporan',
                    children: [
                      InfoRow(
                        label: 'Dilaporkan pada',
                        value: formatDateTime(report.createdAt),
                      ),
                    ],
                  ),

                  // Waktu Ditangani
                  if (report.handledAt != null) ...[
                    const SizedBox(height: 12),
                    InfoCard(
                      icon: Icons.check_circle,
                      iconColor: Colors.green,
                      title: 'Waktu Ditangani',
                      children: [
                        InfoRow(
                          label: 'Ditangani pada',
                          value: formatDateTime(report.handledAt!),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Catatan Petugas
                  if (report.officerNote?.isNotEmpty ?? false) ...[
                    InfoCard(
                      icon: Icons.assignment_turned_in,
                      iconColor: Colors.amber[800]!,
                      title: 'Catatan Petugas',
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          report.officerNote!,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey[800],
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],

                  // --- BAGIAN TOMBOL AKSI ADMIN ---
                  if (isAdmin) ...[
                    // 1. Tombol Tandai Selesai (Hanya jika Pending)
                    if (isPending)
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EditReportScreen(report: report),
                              ),
                            );
                          },
                          icon: const Icon(Icons.edit),
                          label: const Text(
                            'Tandai Laporan Selesai',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 12),

                    // 2. Tombol Hapus Laporan (Di Bawah)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () => _deleteReport(context, ref),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text(
                          'Hapus Laporan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],

                  // Informasi status untuk warga (Non-Admin)
                  if (!isAdmin)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isPending ? Colors.orange[50] : Colors.green[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isPending
                              ? Colors.orange[200]!
                              : Colors.green[200]!,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isPending
                                ? Icons.hourglass_empty
                                : Icons.check_circle,
                            color: isPending ? Colors.orange : Colors.green,
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              isPending
                                  ? 'Menunggu penanganan petugas'
                                  : 'Laporan selesai ditangani',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
