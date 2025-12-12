import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ImgBBService {
  Future<String?> uploadImage(File imageFile) async {
    final apiKey = dotenv.env['IMGBB_API_KEY'];
    final apiUrl =
        dotenv.env['IMGBB_API_URL'] ?? 'https://api.imgbb.com/1/upload';

    if (apiKey == null) {
      print("ERROR: API Key ImgBB belum diisi di .env");
      return null;
    }

    // Setup Request
    final url = Uri.parse('$apiUrl?key=$apiKey');
    final request = http.MultipartRequest('POST', url);

    // Baca file gambar
    final stream = http.ByteStream(imageFile.openRead());
    final length = await imageFile.length();

    // Attach file ke request
    final multipartFile = http.MultipartFile(
      'image',
      stream,
      length,
      filename: imageFile.path.split('/').last,
    );

    request.files.add(multipartFile);

    try {
      // Kirim Request
      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final json = jsonDecode(responseData);
        // --- FIX URL UNTUK MENGHINDARI PEMBLOKIRAN ---
        String rawUrl = json['data']['url'].toString();
        String cleanUrl = rawUrl.trim();
        String antiBlockUrl = cleanUrl.replaceFirst('i.ibb.co', 'i.ibb.co.com');

        print("Upload Sukses! Original: $cleanUrl -> Fixed: $antiBlockUrl");

        return antiBlockUrl;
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
