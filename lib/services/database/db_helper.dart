import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/report_model.dart';

class DatabaseService {
  final CollectionReference _reportsRef = FirebaseFirestore.instance.collection(
    'reports',
  );

  // Menambah Laporan Baru
  Future<void> addReport(ReportModel report) async {
    try {
      await _reportsRef.add(report.toMap());
    } catch (e) {
      throw Exception('Gagal mengirim laporan: $e');
    }
  }

  // Mengambil Stream Data Real-time
  Stream<List<ReportModel>> getReports() {
    return _reportsRef.orderBy('createdAt', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return ReportModel.fromSnapshot(
          doc as DocumentSnapshot<Map<String, dynamic>>,
        );
      }).toList();
    });
  }

  // Mengubah Status Laporan
  Future<void> completeReport(
    String docId,
    String note,
    String photoUrl,
  ) async {
    try {
      await _reportsRef.doc(docId).update({
        'status': 'completed',
        'officerNote': note,
      });
    } catch (e) {
      throw Exception('Gagal update status: $e');
    }
  }

  // Menghapus Laporan
  Future<void> deleteReport(String docId) async {
    try {
      await _reportsRef.doc(docId).delete();
    } catch (e) {
      throw Exception('Gagal menghapus laporan: $e');
    }
  }
}
