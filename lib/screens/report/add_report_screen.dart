import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';

// Import Constants & Controller
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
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
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // Helper UI: Dialog Pilih Sumber Gambar
  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo, color: AppColors.secondary),
              title: const Text(AppStrings.btnPickGallery),
              onTap: () async {
                Navigator.pop(context);
                final f = await ref
                    .read(addReportControllerProvider.notifier)
                    .pickImage(ImageSource.gallery);
                if (f != null) setState(() => _imageFile = f);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: const Text(AppStrings.btnPickCamera),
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addReportControllerProvider);
    final isLoading = state.isLoading;

    // Listener untuk Error/Sukses dari Controller
    ref.listen(addReportControllerProvider, (prev, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${next.error}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.addReportTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Judul
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: AppStrings.labelTitle,
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val!.isEmpty ? AppStrings.errorRequired : null,
              ),
              const SizedBox(height: 16),

              // 2. Deskripsi
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: AppStrings.labelDesc,
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (val) =>
                    val!.isEmpty ? AppStrings.errorRequired : null,
              ),
              const SizedBox(height: 20),

              // 3. Foto
              _imageFile == null
                  ? OutlinedButton.icon(
                      onPressed: () => _showPicker(context),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text(AppStrings.btnTakePhoto),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        foregroundColor: AppColors.primary,
                      ),
                    )
                  : Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            _imageFile!,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(() => _imageFile = null),
                          child: const Text(
                            AppStrings.btnRemovePhoto,
                            style: TextStyle(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),

              const SizedBox(height: 10),

              // 4. Lokasi GPS
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on, color: AppColors.error),
                title: Text(
                  _location == null
                      ? AppStrings.locationPlaceholder
                      : 'Lat: ${_location!.latitude.toStringAsFixed(4)}, Long: ${_location!.longitude.toStringAsFixed(4)}',
                  style: TextStyle(
                    color: _location == null
                        ? AppColors.greyText
                        : AppColors.black,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.my_location,
                    color: AppColors.secondary,
                  ),
                  onPressed: () async {
                    // Panggil Controller untuk ambil lokasi
                    final pos = await ref
                        .read(addReportControllerProvider.notifier)
                        .getCurrentLocation();
                    if (pos != null) setState(() => _location = pos);
                  },
                ),
              ),

              const SizedBox(height: 30),

              // 5. Submit Button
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
                                content: Text(AppStrings.successReport),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                            Navigator.pop(context);
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(AppStrings.errorIncomplete),
                            ),
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                        ),
                      )
                    : const Text(
                        AppStrings.btnSubmit,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
