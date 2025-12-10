import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import '../services/api/imgbb_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report_model.dart';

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

      // uppload gambar ke ImgBB
      final String? imageUrl = await imgService.uploadImage(imageFile);

      if (imageUrl == null) {
        state = AsyncError("Gagal upload gambar", StackTrace.current);
        return false;
      }

      // membuat report model
      final report = ReportModel(
        id: null,
        title: title,
        description: description,
        imageUrl: imageUrl,
        latitude: latitude,
        longitude: longitude,
        status: 'pending',
        createdAt: DateTime.now(),
        officerNote: null,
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
