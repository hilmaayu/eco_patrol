import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../services/api/imgbb_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report_model.dart';
import 'reports_provider.dart';

// provider untuk ImgBBService
final imgBBServiceProvider = Provider<ImgBBService>((ref) => ImgBBService());

// asyncNotifier untuk membuat laporan
class CreateReportNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    return;
  }

  Future<bool> createReport({
    required String title,
    required String description,
    required File imageFile,
    required double latitude,
    required double longitude,
    required String userId,
  }) async {
    state = const AsyncLoading();

    try {
      final imgService = ref.read(imgBBServiceProvider);

      // --- KOMPRESI GAMBAR SEBELUM UPLOAD ---
      final targetPath = '${imageFile.path}_compressed.jpg';

      final XFile? compressedXFile =
          await FlutterImageCompress.compressAndGetFile(
            imageFile.absolute.path,
            targetPath,
            quality: 75,
            minWidth: 1080,
            minHeight: 1080,
          );

      if (compressedXFile == null) {
        state = AsyncError("Gagal mengompresi gambar", StackTrace.current);
        return false;
      }

      final File compressedFile = File(compressedXFile.path);

      // UPLOAD GAMBAR YANG SUDAH DIKOMPRESI ke ImgBB
      final String? imageUrl = await imgService.uploadImage(compressedFile);

      if (imageUrl == null) {
        state = AsyncError("Gagal upload gambar ke ImgBB", StackTrace.current);
        return false;
      }

      // membuat report model
      final report = ReportModel(
        id: null,
        title: title,
        description: description,
        imageUrl: imageUrl, // foto pelapor
        completionImageUrl: null, // belum ada foto admin
        latitude: latitude,
        longitude: longitude,
        status: 'pending',
        createdAt: DateTime.now(),
        handledAt: null, // laporan baru belum ditangani
        officerNote: null,
        reporterUid: userId,
      );

      // menyimpan ke firestore
      await FirebaseFirestore.instance
          .collection('reports')
          .add(report.toMap());

      state = const AsyncData(null);
      return true;
    } catch (e, stackTrace) {
      state = AsyncError(e, stackTrace);
      return false;
    }
  }
}

final createReportProvider = AsyncNotifierProvider<CreateReportNotifier, void>(
  CreateReportNotifier.new,
);

class ReportsActionNotifier {
  final Ref ref;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  ReportsActionNotifier(this.ref);

  // fungsi update
  Future<void> updateReport(ReportModel updatedReport) async {
    if (updatedReport.id == null) {
      throw Exception("Report ID tidak boleh null saat update.");
    }

    final Map<String, dynamic> dataToUpdate = {
      'status': updatedReport.status,
      'officerNote': updatedReport.officerNote,
      'completionImageUrl': updatedReport.completionImageUrl,
      'handledAt': Timestamp.now(), // waktu ditangani
      'updatedAt': Timestamp.now(),
    };

    await _firestore
        .collection('reports')
        .doc(updatedReport.id!)
        .update(dataToUpdate);

    ref.invalidate(reportsProvider);
    ref.invalidate(myReportsProvider);
  }

  // fungsi delete
  Future<void> deleteReport(String reportId) async {
    await _firestore.collection('reports').doc(reportId).delete();
  }
}

final reportsActionProvider = Provider<ReportsActionNotifier>((ref) {
  return ReportsActionNotifier(ref);
});
