import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/report_model.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // membuat dan menyimpan laporan baru
  Future<void> createReport({
    required String title,
    required String description,
    required String imageUrl,
    required double latitude,
    required double longitude,
    required String userId,
  }) async {
    final report = ReportModel(
      title: title,
      description: description,
      imageUrl: imageUrl,
      latitude: latitude,
      longitude: longitude,
      status: 'pending',
      createdAt: DateTime.now(),
      reporterUid: userId,
    );

    await _firestore.collection('reports').add(report.toMap());
  }

  /// mengambil semua laporan
  Stream<List<ReportModel>> getReports() {
    return _firestore
        .collection('reports')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReportModel.fromSnapshot(doc))
              .toList(),
        );
  }

  /// mengambil laporan berdasarkan user
  Stream<List<ReportModel>> getUserReports(String userId) {
    return _firestore
        .collection('reports')
        .where('reporterUid', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReportModel.fromSnapshot(doc))
              .toList(),
        );
  }

  /// update status laporan
  Future<void> updateReportStatus(String reportId, String status) async {
    await _firestore.collection('reports').doc(reportId).update({
      'status': status,
    });
  }

  /// menambah catatan petugas
  Future<void> addOfficerNote(String reportId, String note) async {
    await _firestore.collection('reports').doc(reportId).update({
      'officerNote': note,
      'status': 'selesai',
    });
  }

  /// menghapus laporan
  Future<void> deleteReport(String reportId) async {
    await _firestore.collection('reports').doc(reportId).delete();
  }
}