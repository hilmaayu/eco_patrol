import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report_model.dart';
import 'auth_provider.dart';

// 1. Provider untuk stream SEMUA laporan (Untuk Admin) -> AMAN
final reportsProvider = StreamProvider<List<ReportModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('reports')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) {
          return ReportModel.fromSnapshot(doc);
        }).toList();
      });
});

// 2. Provider untuk laporan SAYA (Untuk Warga) -> AMAN
final myReportsProvider = StreamProvider<List<ReportModel>>((ref) {
  final auth = ref.watch(authProvider);

  // Ambil UID dari Map manual (sudah benar)
  final userUid = auth.currentUser?['uid'];

  if (userUid == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('reports')
      .where('reporterUid', isEqualTo: userUid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) {
          return ReportModel.fromSnapshot(doc);
        }).toList();
      });
});

// 3. userRoleProvider -> KITA HAPUS (Karena sudah tidak dipakai & sumber error)

// 4. Provider Summary -> KITA UPDATE LOGICNYA
final reportsSummaryProvider = Provider<Map<String, int>>((ref) {
  // Ambil auth state langsung
  final auth = ref.watch(authProvider);

  // Ambil role langsung dari Map currentUser (tanpa fungsi getUserRole)
  final userRole = auth.currentUser?['role'] ?? 'warga';

  // Pilih stream berdasarkan role
  final reportsListAsync = userRole == 'admin'
      ? ref.watch(reportsProvider)
      : ref.watch(myReportsProvider);

  final reports = reportsListAsync.value ?? [];

  final total = reports.length;
  final completed = reports.where((r) => r.status == 'selesai').length;
  final pending = total - completed;

  return {'total': total, 'completed': completed, 'pending': pending};
});
