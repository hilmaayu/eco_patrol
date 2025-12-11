import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/report_model.dart';
import 'reports_provider.dart';
import 'auth_provider.dart'; // Import auth provider

final dashboardReportsProvider = FutureProvider<List<ReportModel>>((ref) async {
  // Langsung ambil auth state
  final auth = ref.watch(authProvider);

  // Ambil role langsung dari currentUser map
  final userRole = auth.currentUser?['role'] ?? 'warga';

  if (userRole == 'admin') {
    return await ref.watch(reportsProvider.future);
  } else if (userRole == 'warga') {
    return await ref.watch(myReportsProvider.future);
  } else {
    return await ref.watch(reportsProvider.future);
  }
});
