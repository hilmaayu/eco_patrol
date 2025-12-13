import 'package:flutter/material.dart';
import '../../../../models/report_model.dart';
import '../../../../core/utils/time_utils.dart';
import '../../../../core/constants/app_colors.dart';
import '../../report/detail_report_screen.dart';
import 'status_badge.dart';
import 'officer_note.dart';

class ReportCard extends StatelessWidget {
  final ReportModel report;
  final bool isAdmin;

  const ReportCard({super.key, required this.report, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 1,
      color: isDark ? AppColors.surfaceDark : AppColors.white,
      surfaceTintColor: isDark ? AppColors.surfaceDark : AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  DetailScreen(report: report, isAdmin: isAdmin),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusBadge(status: report.status),
                  const Spacer(),
                  if (isAdmin)
                    const Icon(
                      Icons.visibility,
                      size: 16,
                      color: AppColors.greyIcon,
                    ),
                  if (report.id != null)
                    Text(
                      'ID: ${report.id!.substring(0, 6)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.greyIcon,
                        fontFamily: 'monospace',
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Judul
              Text(
                report.title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  // Teks Judul: Hitam (Light) vs Putih (Dark)
                  color: isDark ? AppColors.white : AppColors.textDark,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Deskripsi
              Text(
                report.description,
                style: TextStyle(
                  color: isDark ? AppColors.grey300 : AppColors.textGrey,
                  fontSize: 13,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Footer
              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    size: 14,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${report.latitude.toStringAsFixed(4)}, ${report.longitude.toStringAsFixed(4)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.grey200 : AppColors.textDark,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.access_time,
                    size: 14,
                    color: AppColors.greyIcon,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    formatTimeAgo(report.createdAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.grey400 : AppColors.textGrey,
                    ),
                  ),
                ],
              ),

              if (report.officerNote != null && report.officerNote!.isNotEmpty)
                OfficerNote(note: report.officerNote!),
            ],
          ),
        ),
      ),
    );
  }
}
