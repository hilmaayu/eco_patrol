import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ImgBBService {
  Future<String?> uploadImage(File imageFile) async {
    // 1. Ambil Konfigurasi dari .env
    final apiKey = dotenv.env['IMGBB_API_KEY'];
    // Gunakan default URL jika di .env kosong
    final apiUrl =
        dotenv.env['IMGBB_API_URL'] ?? 'https://api.imgbb.com/1/upload';

    if (apiKey == null) {
      print("ERROR: API Key ImgBB belum diisi di .env");
      return null;
    }

    // 2. Setup Request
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
      // 3. Kirim Request
      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final json = jsonDecode(responseData);

        // --- BAGIAN PENTING: MANIPULASI URL (ANTI BLOKIR) ---
        String rawUrl = json['data']['url'].toString();

        // Langkah A: Bersihkan spasi/enter yang mungkin nyangkut
        String cleanUrl = rawUrl.trim();

        // Langkah B: Ganti domain yang diblokir (i.ibb.co) dengan mirror (i.ibb.co.com)
        // Ini trik agar gambar bisa dimuat di ISP Indonesia tanpa VPN
        String antiBlockUrl = cleanUrl.replaceFirst('i.ibb.co', 'i.ibb.co.com');

        print("Upload Sukses! Original: $cleanUrl -> Fixed: $antiBlockUrl");

        return antiBlockUrl;
        // ---------------------------------------------------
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
