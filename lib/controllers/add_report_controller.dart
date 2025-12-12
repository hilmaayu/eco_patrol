import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/report_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/api/imgbb_service.dart';
import '../../../services/sensors/camera_services.dart';
import '../../../services/sensors/gps_services.dart';

// State untuk Controller
final addReportControllerProvider =
    StateNotifierProvider.autoDispose<AddReportController, AsyncValue<void>>((
      ref,
    ) {
      return AddReportController(ref);
    });

class AddReportController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  final CameraService _cameraService = CameraService();
  final GpsService _gpsService = GpsService();
  final ImgBBService _imgService = ImgBBService();

  AddReportController(this._ref) : super(const AsyncData(null));

  // Fungsi Logic: Ambil Foto
  Future<File?> pickImage(ImageSource source) async {
    return await _cameraService.pickImage(source);
  }

  // Fungsi Logic: Ambil Lokasi
  Future<Position?> getCurrentLocation() async {
    state = const AsyncLoading();
    try {
      final position = await _gpsService.getCurrentLocation();
      state = const AsyncData(null);
      return position;
    } catch (e, st) {
      state = AsyncError(e, st);
      return null;
    }
  }

  // Fungsi Logic: Submit Laporan
  Future<bool> submitReport({
    required String title,
    required String description,
    required File imageFile,
    required Position location,
  }) async {
    state = const AsyncLoading();

    try {
      // 1. Upload Gambar
      final imgUrl = await _imgService.uploadImage(imageFile);
      if (imgUrl == null) throw Exception("Gagal upload gambar");

      // 2. Ambil User
      final user = _ref.read(authProvider).currentUser;
      if (user == null) throw Exception("User tidak ditemukan");

      // 3. Buat Model
      final report = ReportModel(
        title: title,
        description: description,
        imageUrl: imgUrl,
        latitude: location.latitude,
        longitude: location.longitude,
        status: 'pending',
        createdAt: DateTime.now(),
        reporterUid: user['uid'],
      );

      // 4. Simpan ke Firestore
      await FirebaseFirestore.instance
          .collection('reports')
          .add(report.toMap());

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }
}
