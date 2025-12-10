import 'package:flutter/material.dart';
import '../../models/report_model.dart';

class DetailScreen extends StatelessWidget {
  final ReportModel report;
  final bool isAdmin;

  const DetailScreen({
    super.key,
    required this.report,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        backgroundColor: Colors.green[100],
      ),
      body: Center(
        child: Text('Detail Screen - Testing'),
      ),
    );
  }
}