import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Image Upload Service with ImgBB API
class ImgBBService {
  Future<String?> uploadImage(File imageFile) async {
    final apiKey = dotenv.env['IMGBB_API_KEY'];
    final apiUrl = dotenv.env['IMGBB_API_URL'];

    if (apiKey == null) {
      print("ERROR: API Key ImgBB belum diisi di .env");
      return null;
    }

    final url = Uri.parse('$apiUrl?key=$apiKey');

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
