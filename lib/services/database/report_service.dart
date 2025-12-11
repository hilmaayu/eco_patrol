import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/report_model.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Membuat dan menyimpan laporan baru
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
      completionImageUrl: null, // belum ada foto admin
      latitude: latitude,
      longitude: longitude,
      status: 'pending',
      createdAt: DateTime.now(),
      handledAt: null, // laporan baru belum ditangani
      officerNote: null,
      reporterUid: userId,
    );

    await _firestore.collection('reports').add(report.toMap());
  }

  /// Mengambil semua laporan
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

  /// Mengambil laporan berdasarkan user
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

  /// Update status laporan
  Future<void> updateReportStatus(String reportId, String status) async {
    // Penting: gunakan Map<String, dynamic> agar bisa menambahkan Timestamp
    final Map<String, dynamic> updateData = {'status': status};
    if (status.toLowerCase() == 'selesai') {
      updateData['handledAt'] = Timestamp.now(); // waktu ditangani
    }
    await _firestore.collection('reports').doc(reportId).update(updateData);
  }

  /// Menambah catatan petugas (opsional dengan foto sesudah)
  Future<void> addOfficerNote(
    String reportId,
    String note, {
    String? completionImageUrl,
  }) async {
    // Penting: Map<String, dynamic> untuk Timestamp dan optional String
    final Map<String, dynamic> updateData = {
      'officerNote': note,
      'status': 'selesai',
      'handledAt': Timestamp.now(),
    };

    if (completionImageUrl != null) {
      updateData['completionImageUrl'] = completionImageUrl;
    }

    await _firestore.collection('reports').doc(reportId).update(updateData);
  }

  /// Menghapus laporan
  Future<void> deleteReport(String reportId) async {
    await _firestore.collection('reports').doc(reportId).delete();
  }
}
