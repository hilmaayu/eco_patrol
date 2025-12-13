import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/report_model.dart';
import '../../providers/report_provider.dart';
import '../../core/utils/time_utils.dart';

// Import Constants & Widgets
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../dashboard/widgets/status_badge.dart';
import '../dashboard/widgets/info_card.dart';
import '../dashboard/widgets/info_row.dart';
import '../dashboard/widgets/network_image_viewer.dart';
import 'edit_report_screen.dart';

class DetailScreen extends ConsumerWidget {
  final ReportModel report;
  final bool isAdmin;

  const DetailScreen({super.key, required this.report, required this.isAdmin});

  Future<void> _deleteReport(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.confirmDeleteTitle),
        content: const Text(AppStrings.confirmDeleteMsg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text(AppStrings.btnDelete),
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
              content: Text(AppStrings.successDelete),
              backgroundColor: AppColors.primary,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppColors.error,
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
          backgroundColor: AppColors.black,
          appBar: AppBar(
            backgroundColor: AppColors.black,
            iconTheme: const IconThemeData(color: AppColors.white),
            title: const Text(
              AppStrings.photoSection,
              style: TextStyle(color: AppColors.white),
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              child: NetworkImageViewer(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Widget Gambar Kecil
  Widget _imageCard({
    required BuildContext context,
    required String label,
    required String? imageUrl,
    required String emptyText,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.grey400 : AppColors.textGrey,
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
                    child: NetworkImageViewer(imageUrl: imageUrl),
                  )
                : Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : AppColors.grey100,
                      border: Border.all(
                        color: isDark ? Colors.grey[800]! : AppColors.grey300,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        emptyText,
                        style: TextStyle(
                          color: isDark
                              ? AppColors.grey400
                              : AppColors.textGrey,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPending = report.status == 'pending';
    // 1. Cek Mode Gelap
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.detailTitle)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER STATUS
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.primarySubtle,
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? Colors.grey[800]! : AppColors.primaryLight,
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge(status: report.status),
                      const Spacer(),
                      Text(
                        'ID: ${report.id?.substring(0, 8) ?? 'N/A'}',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.grey400
                              : AppColors.textGrey,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    report.title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.white : AppColors.textDark,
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
                  // DESKRIPSI
                  Text(
                    AppStrings.descSection,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.grey400 : AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    report.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark ? AppColors.grey200 : AppColors.textDark,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // FOTO
                  Text(
                    AppStrings.photoSection,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.grey400 : AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _imageCard(
                    context: context,
                    label: AppStrings.photoBefore,
                    imageUrl: report.imageUrl,
                    emptyText: AppStrings.photoEmptyBefore,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 16),
                  _imageCard(
                    context: context,
                    label: AppStrings.photoAfter,
                    imageUrl: report.completionImageUrl,
                    emptyText: AppStrings.photoEmptyAfter,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 24),

                  // LOKASI & WAKTU
                  InfoCard(
                    icon: Icons.location_on,
                    iconColor: AppColors.error,
                    title: AppStrings.locationSection,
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
                  InfoCard(
                    icon: Icons.calendar_today,
                    iconColor: AppColors.secondary,
                    title: AppStrings.timeSection,
                    children: [
                      InfoRow(
                        label: 'Dilaporkan',
                        value: formatDateTime(report.createdAt),
                      ),
                    ],
                  ),

                  if (report.handledAt != null) ...[
                    const SizedBox(height: 12),
                    InfoCard(
                      icon: Icons.check_circle,
                      iconColor: AppColors.primary,
                      title: AppStrings.handledSection,
                      children: [
                        InfoRow(
                          label: 'Ditangani',
                          value: formatDateTime(report.handledAt!),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 24),

                  // CATATAN PETUGAS
                  if (report.officerNote?.isNotEmpty ?? false) ...[
                    InfoCard(
                      icon: Icons.assignment_turned_in,
                      iconColor: AppColors.noteIcon,
                      title: AppStrings.noteSection,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          report.officerNote!,
                          style: TextStyle(
                            fontSize: 15,
                            color: isDark
                                ? AppColors.grey200
                                : AppColors.textDark,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],

                  // ACTIONS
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
                            AppStrings.btnMarkComplete,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.white,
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
                          AppStrings.btnDelete,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          foregroundColor: AppColors.white,
                        ),
                      ),
                    ),
                  ],

                  // WARGA STATUS
                  if (!isAdmin)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isPending
                            ? (isDark
                                  ? Colors.orange[900]!.withOpacity(0.2)
                                  : AppColors.pendingSubtle)
                            : (isDark
                                  ? Colors.green[900]!.withOpacity(0.2)
                                  : AppColors.primarySubtle),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isPending
                              ? AppColors.pendingBorder
                              : AppColors.primaryLight,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isPending
                                ? Icons.hourglass_empty
                                : Icons.check_circle,
                            color: isPending
                                ? AppColors.pending
                                : AppColors.primary,
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              isPending
                                  ? AppStrings.msgPending
                                  : AppStrings.msgCompleted,
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark
                                    ? AppColors.white
                                    : AppColors.textDark,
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
