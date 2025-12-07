import 'dart:io';
import 'package:flutter/material.dart';
import '../services/api/imgbb_service.dart';

class ReportProvider with ChangeNotifier {
  final ImgBBService _imgBBService = ImgBBService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<bool> createReport({
    required String title,
    required String description,
    required File imageFile,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      String? imageUrl = await _imgBBService.uploadImage(imageFile);

      if (imageUrl != null) {
        print("Upload Sukses: $imageUrl");
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print("Error di Provider: $e");
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
