import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';

import '../../models/report_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/api/imgbb_service.dart';
import '../../services/database/report_service.dart';

class AddReportScreen extends ConsumerStatefulWidget {
  const AddReportScreen({super.key});

  @override
  ConsumerState<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends ConsumerState<AddReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  File? _imageFile;
  Position? _currentLocation;
  bool _isLoading = false;

  // ambil foto
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  // ambil lokasi
  Future<void> _tagLocation() async {
    try {
      setState(() => _isLoading = true);
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() => _currentLocation = position);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lokasi berhasil ditandai!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal ambil lokasi: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // submit laporan
  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate() || _imageFile == null || _currentLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi Judul, Deskripsi, Foto, dan Lokasi.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // upload image ke ImgBB
      final imgbbUrl = await ImgBBService().uploadImage(_imageFile!);
      if (imgbbUrl == null) throw Exception('Upload gambar gagal.');

      // ambil user
      final currentUser = ref.read(authProvider).currentUser;
      if (currentUser == null) throw Exception('Pengguna belum login.');

      // panggil service untuk simpan laporan
      await ReportService().createReport(
        title: _titleController.text,
        description: _descriptionController.text,
        imageUrl: imgbbUrl,
        latitude: _currentLocation!.latitude,
        longitude: _currentLocation!.longitude,
        uid: currentUser.uid,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Laporan berhasil dibuat!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat laporan: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Laporan Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Judul Laporan'),
                validator: (v) => v == null || v.isEmpty ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                maxLines: 4,
                validator: (v) => v == null || v.isEmpty ? 'Deskripsi wajib diisi' : null,
              ),
              const SizedBox(height: 24),
              _imageFile == null
                  ? TextButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Ambil Foto'),
                    )
                  : Image.file(_imageFile!, height: 200),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.location_on),
                title: Text(_currentLocation == null
                    ? 'Lokasi belum ditandai'
                    : 'Lat: ${_currentLocation!.latitude}, Long: ${_currentLocation!.longitude}'),
                trailing: ElevatedButton(
                  onPressed: _tagLocation,
                  child: const Text('Tag Lokasi'),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitReport,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Kirim Laporan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}