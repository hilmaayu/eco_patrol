import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../core/constants/app_strings.dart';

// Image Upload Service with ImgBB API
class ImgBBService {
  Future<String?> uploadImage(File imageFile) async {
    final url = Uri.parse(
      '${AppStrings.imgbbApiUrl}?key=${AppStrings.imgbbApiKey}',
    );

    final request = http.MultipartRequest('POST', url);

    final stream = http.ByteStream(imageFile.openRead());
    final length = await imageFile.length();

    final multipartFile = http.MultipartFile(
      'image',
      stream,
      length,
      filename: imageFile.path.split('/').last,
    );

    request.files.add(multipartFile);

    try {
      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final json = jsonDecode(responseData);

        return json['data']['url'];
      } else {
        print('Gagal Upload ke ImgBB. Status: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error Upload Service: $e');
      return null;
    }
  }
}
