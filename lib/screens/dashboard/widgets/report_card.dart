// lib/screens/dashboard/widgets/report_card.dart
import 'package:flutter/material.dart';
import '../../../models/report_model.dart';
import '../../report/detail_report_screen.dart';
import '../../../core/utils/time_utils.dart';
import 'status_badge.dart';
import 'officer_note.dart';

class ReportCard extends StatelessWidget {
  final ReportModel report;
  final bool isAdmin;

  const ReportCard({super.key, required this.report, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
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
                    const Icon(Icons.visibility, size: 16, color: Colors.grey),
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

              // Lokasi & Waktu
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
                    formatTimeAgo(report.createdAt),
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DetailScreen(report: report, isAdmin: isAdmin),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: const Text('Detail'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.green[700],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                  ),
                ),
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
