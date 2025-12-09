import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/report_model.dart';

class ReportService {
  final _firestore = FirebaseFirestore.instance;

  /// Membuat objek ReportModel lalu simpan ke Firestore
  Future<void> createReport({
    required String title,
    required String description,
    required String imageUrl,
    required double latitude,
    required double longitude,
    required String uid,
  }) async {
    final report = ReportModel(
      title: title,
      description: description,
      imageUrl: imageUrl,
      latitude: latitude,
      longitude: longitude,
      status: 'Pending',
      createdAt: DateTime.now(),
    );

    await addReport(report, uid);
  }

  /// Simpan laporan ke Firestore
  Future<void> addReport(ReportModel report, String uid) async {
    final map = report.toMap();
    map['reporterUid'] = uid;
    await _firestore.collection('reports').add(map);
  }
}