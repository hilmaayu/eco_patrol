// lib/screens/report/add_report_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/report_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/api/imgbb_service.dart';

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

  bool _isLocationLoading = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // --- FUNGSI PILIH GAMBAR + KOMPRESI ---
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final selectedSource = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari Galeri'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil dari Kamera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (selectedSource == null) return;

    // TAMBAHKAN PARAMETER KOMPRESI DISINI
    final pickedFile = await picker.pickImage(
      source: selectedSource,
      maxWidth: 1080, // Batasi lebar maks 1080px
      maxHeight: 1080, // Batasi tinggi maks 1080px
      imageQuality: 70, // Turunkan kualitas JPEG ke 70%
    );

    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  void _clearImage() => setState(() => _imageFile = null);

  void _clearLocation() {
    setState(() => _currentLocation = null);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lokasi berhasil dibatalkan.')),
      );
    }
  }

  Future<void> _tagLocation() async {
    setState(() => _isLocationLoading = true);

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('GPS harus diaktifkan.')));
      }
      setState(() => _isLocationLoading = false);
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Izin lokasi ditolak.')));
        }
        setState(() => _isLocationLoading = false);
        return;
      }
    }

    try {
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal mengambil lokasi: $e')));
      }
    } finally {
      setState(() => _isLocationLoading = false);
    }
  }

  Future<void> _submitReport() async {
    if (_formKey.currentState!.validate() &&
        _imageFile != null &&
        _currentLocation != null) {
      setState(() => _isSubmitting = true);

      try {
        // Upload Gambar (Service ini sudah otomatis mengubah domain ke .com)
        final imgbbUrl = await ImgBBService().uploadImage(_imageFile!);

        if (imgbbUrl == null) {
          throw Exception('Gagal upload gambar ke ImgBB.');
        }

        final currentUser = ref.read(authProvider).currentUser;
        if (currentUser == null) {
          throw Exception('Pengguna belum login.');
        }

        // Ambil UID dari Map manual
        final userId = currentUser['uid'];

        final reportModel = ReportModel(
          title: _titleController.text,
          description: _descriptionController.text,
          imageUrl: imgbbUrl, // URL ini sekarang sudah aman (.com)
          completionImageUrl: null,
          latitude: _currentLocation!.latitude,
          longitude: _currentLocation!.longitude,
          status: 'pending',
          createdAt: DateTime.now(),
          handledAt: null,
          officerNote: null,
          reporterUid: userId,
        );

        await FirebaseFirestore.instance
            .collection('reports')
            .add(reportModel.toMap());

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Laporan berhasil dibuat!')),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Gagal membuat laporan: $e')));
        }
      } finally {
        setState(() => _isSubmitting = false);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Harap lengkapi Judul, Deskripsi, Foto, dan Lokasi.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Laporan Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Judul
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Laporan',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Judul tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 16),

              // Deskripsi
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Detail',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Deskripsi tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 24),

              // Foto
              _imageFile == null
                  ? Container(
                      height: 200,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: TextButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Ambil Foto Laporan'),
                        ),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.file(
                          _imageFile!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: _pickImage,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Ganti Foto'),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: _clearImage,
                              icon: const Icon(Icons.close, color: Colors.red),
                              label: const Text(
                                'Hapus Foto',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
              const SizedBox(height: 24),

              // Lokasi
              ListTile(
                leading: const Icon(Icons.location_on),
                title: const Text('Lokasi Laporan'),
                subtitle: Text(
                  _currentLocation == null
                      ? 'Lokasi belum ditandai'
                      : 'Lat: ${_currentLocation!.latitude.toStringAsFixed(4)}, '
                            'Long: ${_currentLocation!.longitude.toStringAsFixed(4)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: _isLocationLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : _currentLocation == null
                    ? ElevatedButton(
                        onPressed: _tagLocation,
                        child: const Text('Tag Lokasi Terkini'),
                      )
                    : TextButton.icon(
                        onPressed: _clearLocation,
                        icon: const Icon(Icons.close, color: Colors.red),
                        label: const Text(
                          'Batal',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
              ),
              const SizedBox(height: 32),

              // Submit
              ElevatedButton(
                onPressed: _isSubmitting || _isLocationLoading
                    ? null
                    : _submitReport,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Kirim Laporan',
                        style: TextStyle(fontSize: 18),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
