import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/report_model.dart';
import '../../../services/api/imgbb_service.dart';
import '../../../services/sensors/camera_services.dart';
import '../../../providers/report_provider.dart';

final editReportControllerProvider =
    StateNotifierProvider.autoDispose<EditReportController, AsyncValue<void>>((
      ref,
    ) {
      return EditReportController(ref);
    });

class EditReportController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  final CameraService _cameraService = CameraService();
  final ImgBBService _imgService = ImgBBService();

  EditReportController(this._ref) : super(const AsyncData(null));

  // Logic Ambil Foto
  Future<File?> pickImage(ImageSource source) async {
    return await _cameraService.pickImage(source);
  }

  // Logic Update Laporan
  Future<bool> markAsCompleted({
    required ReportModel originalReport,
    required File completionImage,
    required String officerNote,
  }) async {
    state = const AsyncLoading();
    try {
      // 1. Upload Foto Bukti
      final url = await _imgService.uploadImage(completionImage);
      if (url == null) throw Exception("Gagal upload foto bukti");

      // 2. Siapkan Model Baru
      final updatedReport = ReportModel(
        id: originalReport.id,
        reporterUid: originalReport.reporterUid,
        title: originalReport.title,
        description: originalReport.description,
        imageUrl: originalReport.imageUrl,
        completionImageUrl: url,
        latitude: originalReport.latitude,
        longitude: originalReport.longitude,
        status: 'selesai',
        officerNote: officerNote,
        createdAt: originalReport.createdAt,
        handledAt: DateTime.now(),
      );

      // 3. Update Firestore
      await _ref.read(reportsActionProvider).updateReport(updatedReport);

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }
}
