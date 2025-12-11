import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Import untuk CachedNetworkImage
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/report_model.dart';
import '../../providers/report_provider.dart';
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
        // Menggunakan reportsActionProvider untuk delete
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

  // FUNGSI BARU UNTUK MENAMPILKAN GAMBAR FULL SIZE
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
            // InteractiveViewer memungkinkan zoom/geser
            child: InteractiveViewer(
              panEnabled: true,
              minScale: 0.5,
              maxScale: 4.0,
              // GANTI Image.network dengan CachedNetworkImage di sini
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain, // Menampilkan gambar full di tengah
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                errorWidget: (context, url, error) => const Center(
                  child: Icon(
                    Icons.broken_image,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPending = report.status == 'pending';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        backgroundColor: Colors.green[100],
        actions: [
          // Tombol delete hanya untuk admin
          if (isAdmin)
            IconButton(
              onPressed: () => _deleteReport(context, ref),
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus Laporan',
              color: Colors.red,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                      _buildStatusBadge(report.status),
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

                  const Text(
                    'Foto Laporan / Hasil Pengerjaan (Tap untuk melihat full)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (report.imageUrl.isNotEmpty)
                    // GAMBAR DARI IMBBB (URL) DENGAN DETECTOR FULL SCREEN
                    GestureDetector(
                      onTap: () =>
                          _showImageFullScreen(context, report.imageUrl),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        // GANTI Image.network dengan CachedNetworkImage di sini
                        child: CachedNetworkImage(
                          imageUrl: report.imageUrl,
                          width: double.infinity,
                          height:
                              200, // Tambahkan tinggi tetap agar placeholder tidak melompat
                          fit: BoxFit.cover,
                          // Menggantikan loadingBuilder
                          placeholder: (context, url) => Container(
                            height: 200,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const CircularProgressIndicator(),
                          ),
                          // Menggantikan errorBuilder
                          errorWidget: (context, url, error) => Container(
                            height: 200,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.broken_image,
                                    size: 50,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Gagal memuat gambar',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Center(
                        child: Text(
                          'Tidak ada foto',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),

                  _buildInfoCard(
                    icon: Icons.location_on,
                    iconColor: Colors.red,
                    title: 'Lokasi Laporan',
                    children: [
                      _buildInfoRow(
                        'Latitude',
                        report.latitude.toStringAsFixed(6),
                      ),
                      const SizedBox(height: 4),
                      _buildInfoRow(
                        'Longitude',
                        report.longitude.toStringAsFixed(6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _buildInfoCard(
                    icon: Icons.calendar_today,
                    iconColor: Colors.blue,
                    title: 'Waktu Pelaporan',
                    children: [
                      _buildInfoRow(
                        'Dilaporkan pada',
                        _formatDateTime(report.createdAt),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // CATATAN PETUGAS (JIKA SUDAH SELESAI)
                  if (report.officerNote != null &&
                      report.officerNote!.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.amber[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber[200]!, width: 2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.assignment_turned_in,
                                color: Colors.amber[800],
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Catatan Petugas',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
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
                    ),
                    const SizedBox(height: 16),
                  ],

                  // TOMBOL EDIT HANYA UNTUK ADMIN/PETUGAS DAN STATUS PENDING
                  if (isAdmin && isPending)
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

                  // INFORMASI STATUS UNTUK WARGA (Non-Admin)
                  if (!isAdmin) ...[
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
                                  ? 'Laporan Anda sedang menunggu ditangani oleh petugas'
                                  : 'Laporan Anda telah selesai ditangani',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Utility Widgets dan Fungsi ---
  Widget _buildStatusBadge(String status) {
    // Memastikan status dibandingkan dengan huruf kecil (sudah diatasi di ReportModel)
    final isCompleted = status == 'selesai';
    final Color color = isCompleted ? Colors.green : Colors.orange;
    final icon = isCompleted ? Icons.check_circle : Icons.pending;
    final text = isCompleted ? 'SELESAI' : 'PENDING';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha((255 * 0.15).round()),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
        ),
        const Text(': ', style: TextStyle(fontSize: 13)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime date) {
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
