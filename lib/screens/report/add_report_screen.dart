import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../../controllers/add_report_controller.dart';

class AddReportScreen extends ConsumerStatefulWidget {
  const AddReportScreen({super.key});

  @override
  ConsumerState<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends ConsumerState<AddReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  File? _imageFile;
  Position? _location;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addReportControllerProvider);
    final isLoading = state.isLoading;

    ref.listen(addReportControllerProvider, (prev, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${next.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Buat Laporan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 20),

              // Image Picker
              _imageFile == null
                  ? OutlinedButton.icon(
                      onPressed: () => _showPicker(context),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Ambil Foto'),
                    )
                  : Column(
                      children: [
                        Image.file(_imageFile!, height: 200, fit: BoxFit.cover),
                        TextButton(
                          onPressed: () => setState(() => _imageFile = null),
                          child: const Text(
                            'Hapus Foto',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),

              const SizedBox(height: 10),

              // GPS
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on),
                title: Text(
                  _location == null
                      ? 'Lokasi belum diambil'
                      : 'Lat: ${_location!.latitude}, Long: ${_location!.longitude}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.my_location),
                  onPressed: () async {
                    final pos = await ref
                        .read(addReportControllerProvider.notifier)
                        .getCurrentLocation();
                    if (pos != null) setState(() => _location = pos);
                  },
                ),
              ),

              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        if (_formKey.currentState!.validate() &&
                            _imageFile != null &&
                            _location != null) {
                          final success = await ref
                              .read(addReportControllerProvider.notifier)
                              .submitReport(
                                title: _titleController.text,
                                description: _descController.text,
                                imageFile: _imageFile!,
                                location: _location!,
                              );
                          if (success && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Berhasil!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            Navigator.pop(context);
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Lengkapi data!')),
                          );
                        }
                      },
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text('KIRIM LAPORAN'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Galeri'),
              onTap: () async {
                Navigator.pop(context);
                final f = await ref
                    .read(addReportControllerProvider.notifier)
                    .pickImage(ImageSource.gallery);
                if (f != null) setState(() => _imageFile = f);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera),
              title: const Text('Kamera'),
              onTap: () async {
                Navigator.pop(context);
                final f = await ref
                    .read(addReportControllerProvider.notifier)
                    .pickImage(ImageSource.camera);
                if (f != null) setState(() => _imageFile = f);
              },
            ),
          ],
        ),
      ),
    );
  }
}
