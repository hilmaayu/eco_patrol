import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// import provider dan model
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

  // VAR STATE LOADING YANG BENAR
  bool _isLocationLoading = false; 
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // integrasi kamera dan galeri
  Future<void> _pickImage() async {
    final picker = ImagePicker();

    // bottom sheet untuk memilih sumber foto (Kamera atau Galeri)
    final selectedSource = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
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
        );
      },
    );

    if (selectedSource == null) return;

    // ambil berdasarkan yang dipilih
    final pickedFile = await picker.pickImage(source: selectedSource);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  // Hapus foto yang sudah dipilih
  void _clearImage() {
    setState(() {
      _imageFile = null;
    });
  }

  // Hapus lokasi yang sudah ditandai
  void _clearLocation() {
    setState(() {
      _currentLocation = null;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lokasi berhasil dibatalkan.')),
      );
    }
  }

  // integrasi gps
  Future<void> _tagLocation() async {
    setState(() => _isLocationLoading = true); 

    // cek status lokasi
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('GPS harus diaktifkan.')),
        );
      }
      setState(() => _isLocationLoading = false);
      return;
    }

    // izin lokasi
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Izin lokasi ditolak.')),
          );
        }
        setState(() => _isLocationLoading = false);
        return;
      }
    }

    // ambil koordinat
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentLocation = position;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lokasi berhasil ditandai!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengambil lokasi: $e')),
        );
      }
    } finally {
      setState(() => _isLocationLoading = false); 
    }
  }

  // nambah (Insert)
  Future<void> _submitReport() async {
    if (_formKey.currentState!.validate() &&
        _imageFile != null &&
        _currentLocation != null) {
      
      setState(() => _isSubmitting = true); 

      try {
        final imgbbUrl = await ImgBBService().uploadImage(_imageFile!);

        if (imgbbUrl == null) {
          throw Exception('Gagal mengupload gambar ke ImgBB.');
        }

        // identifikasi unik pengguna saat ini
        final currentUser = ref.read(authProvider).currentUser;
        if (currentUser == null) {
          throw Exception('Pengguna belum login.');
        }

        // C. buat model laporan
        final reportModel = ReportModel(
          title: _titleController.text,
          description: _descriptionController.text,
          imageUrl: imgbbUrl,
          latitude: _currentLocation!.latitude,
          longitude: _currentLocation!.longitude,
          status: 'Pending',
          createdAt: DateTime.now(),
          officerNote: null,
        );

        final reportMap = reportModel.toMap();

        reportMap['reporterUid'] = currentUser.uid;

        await FirebaseFirestore.instance.collection('reports').add(reportMap);

        // notifikasi sukses
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Laporan berhasil dibuat!')),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal membuat laporan: ${e.toString()}')),
          );
        }
      } finally {
        setState(() => _isSubmitting = false); 
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Harap lengkapi Judul, Deskripsi, Foto, dan Lokasi.')),
        );
      }
    }
  }

  // UI implementasi
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Laporan Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // form input judul
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                    labelText: 'Judul Laporan', border: OutlineInputBorder()),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Judul tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 16),
              // form input deskripsi
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                    labelText: 'Deskripsi Detail', border: OutlineInputBorder()),
                maxLines: 4,
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Deskripsi tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 24),

              // kamera & preview foto
              _imageFile == null
                  ? Container(
                      height: 200,
                      decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8)),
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
                        Image.file(_imageFile!,
                            height: 200, width: double.infinity, fit: BoxFit.cover),
                        Row(
                          children: [
                            TextButton.icon(
                                onPressed: _pickImage,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Ganti Foto')),
                            TextButton.icon(
                                onPressed: _clearImage,
                                icon: const Icon(Icons.close, color: Colors.red),
                                label: const Text('Hapus Foto',
                                    style: TextStyle(color: Colors.red))),
                          ],
                        ),
                      ],
                    ),
              const SizedBox(height: 24),

              // gps Lokasi
              ListTile(
                leading: const Icon(Icons.location_on),
                title: const Text('Lokasi Laporan'),
                subtitle: Text(
                  _currentLocation == null
                      ? 'Lokasi belum ditandai'
                      : 'Lat: ${_currentLocation!.latitude.toStringAsFixed(4)}, Long: ${_currentLocation!.longitude.toStringAsFixed(4)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: _isLocationLoading
                    ? const CircularProgressIndicator()
                    : _currentLocation == null
                        ? ElevatedButton(
                            onPressed: _tagLocation,
                            child: const Text('Tag Lokasi Terkini'),
                          )
                        : TextButton.icon(
                            onPressed: _clearLocation,
                            icon: const Icon(Icons.close, color: Colors.red),
                            label: const Text('Batal',
                                style: TextStyle(color: Colors.red)),
                          ),
              ),
              const SizedBox(height: 32),

              // tombol submit laporan
              ElevatedButton(
                onPressed: _isSubmitting || _isLocationLoading ? null : _submitReport,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Kirim Laporan', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}