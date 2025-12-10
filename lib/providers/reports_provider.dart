// lib/providers/reports_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report_model.dart';
import 'auth_provider.dart';

// provider untuk stream semua laporan (admin)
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

// provider untuk reports berdasarkan user yang login (warga)
final myReportsProvider = StreamProvider<List<ReportModel>>((ref) {
  final auth = ref.watch(authProvider);
  final user = auth.currentUser;

  if (user == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('reports')
      .where('reporterUid', isEqualTo: user.uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) {
          return ReportModel.fromSnapshot(doc);
        }).toList();
      });
});

// provider untuk mendapatkan role user
final userRoleProvider = FutureProvider<String>((ref) async {
  final auth = ref.watch(authProvider);
  return await auth.getUserRole();
});

// provider untuk ringkasan laporan (filtering berdasarkan role)
final reportsSummaryProvider = Provider<Map<String, int>>((ref) {
  // mendapatkan role pengguna
  final userRoleAsync = ref.watch(userRoleProvider);
  final userRole = userRoleAsync.value;

  if (userRole == null) {
    return {'total': 0, 'completed': 0, 'pending': 0};
  }

  final reportsListAsync = userRole == 'admin'
      ? ref.watch(reportsProvider)
      : ref.watch(myReportsProvider);

  // menghitung ringkasan dari daftar yang sudah difilter
  final reports = reportsListAsync.value ?? [];

  final total = reports.length;
  final completed = reports.where((r) => r.status == 'selesai').length;
  final pending = total - completed;

  return {'total': total, 'completed': completed, 'pending': pending};
});
