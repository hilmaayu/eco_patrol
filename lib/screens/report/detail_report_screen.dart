// lib/screens/report/detail_report_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/report_model.dart';
import '../../providers/report_provider.dart';
import '../../core/utils/time_utils.dart';
import '../dashboard/widgets/status_badge.dart';
import '../dashboard/widgets/info_card.dart';
import '../dashboard/widgets/info_row.dart';
import 'edit_report_screen.dart';

class DetailScreen extends ConsumerWidget {
  final ReportModel report;
  final bool isAdmin;

  const DetailScreen({super.key, required this.report, required this.isAdmin});

  Future<void> _deleteReport(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Apakah Anda yakin ingin menghapus laporan ini?'),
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
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                errorWidget: (context, url, error) => const Icon(
                  Icons.broken_image,
                  color: Colors.white,
                  size: 50,
                ),
              ),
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
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[200],
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[200],
                        child: const Center(
                          child: Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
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
        // Hapus tombol delete di AppBar untuk UX lebih baik
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                StatusBadge(status: report.status),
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
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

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

            // Foto vertical
            const Text(
              'Foto Sebelum & Sesudah (Tap untuk melihat full)',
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
            if (report.officerNote?.isNotEmpty ?? false)
              InfoCard(
                icon: Icons.note_alt,
                iconColor: Colors.teal,
                title: 'Catatan Petugas',
                children: [
                  const SizedBox(height: 4),
                  Text(
                    report.officerNote!,
                    style: const TextStyle(fontSize: 14, height: 1.6),
                  ),
                ],
              ),

            const SizedBox(height: 24),

            // Tombol aksi di bawah untuk admin
            if (isAdmin) ...[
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
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => _deleteReport(context, ref),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text(
                    'Hapus Laporan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

            // Informasi status untuk warga
            if (!isAdmin)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isPending ? Colors.orange[50] : Colors.green[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isPending ? Colors.orange[200]! : Colors.green[200]!,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isPending ? Icons.hourglass_empty : Icons.check_circle,
                      color: isPending ? Colors.orange : Colors.green,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isPending
                            ? 'Laporan Anda sedang menunggu ditangani oleh petugas'
                            : 'Laporan Anda telah selesai ditangani',
                        style: TextStyle(fontSize: 14, color: Colors.grey[800]),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
