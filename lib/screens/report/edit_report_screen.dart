import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/report_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../dashboard/widgets/info_row.dart';
import '../../controllers/edit_report_controller.dart';

class EditReportScreen extends ConsumerStatefulWidget {
  final ReportModel report;
  const EditReportScreen({super.key, required this.report});

  @override
  ConsumerState<EditReportScreen> createState() => _EditReportScreenState();
}

class _EditReportScreenState extends ConsumerState<EditReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  File? _completionImage;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.secondary),
              title: const Text(AppStrings.btnPickCamera),
              onTap: () async {
                Navigator.pop(context);
                final file = await ref
                    .read(editReportControllerProvider.notifier)
                    .pickImage(ImageSource.camera);
                if (file != null) setState(() => _completionImage = file);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: AppColors.primary,
              ),
              title: const Text(AppStrings.btnPickGallery),
              onTap: () async {
                Navigator.pop(context);
                final file = await ref
                    .read(editReportControllerProvider.notifier)
                    .pickImage(ImageSource.gallery);
                if (file != null) setState(() => _completionImage = file);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(editReportControllerProvider);
    final isLoading = state.isLoading;

    // 1. Deteksi Dark Mode
    final isDark = Theme.of(context).brightness == Brightness.dark;

    ref.listen(editReportControllerProvider, (prev, next) {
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
      appBar: AppBar(title: const Text(AppStrings.editTitle)),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(AppStrings.processing),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.surfaceDark
                            : AppColors.secondarySubtle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? Colors.grey[800]!
                              : AppColors.secondaryBorder,
                        ),
                      ),
                      child: Column(
                        children: [
                          InfoRow(label: "Judul", value: widget.report.title),
                          const SizedBox(height: 8),
                          InfoRow(
                            label: "Deskripsi",
                            value: widget.report.description,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- INPUT CATATAN ---
                    Text(
                      AppStrings.labelNote,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.white : AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _noteController,
                      maxLines: 4,
                      style: TextStyle(
                        color: isDark ? AppColors.white : AppColors.black,
                      ),
                      decoration: InputDecoration(
                        hintText: AppStrings.hintNote,
                        hintStyle: TextStyle(
                          color: isDark
                              ? AppColors.grey400
                              : AppColors.greyText,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: isDark
                            ? const Color(0xFF2C2C2C)
                            : AppColors.grey50,
                      ),
                      validator: (val) => (val == null || val.length < 5)
                          ? AppStrings.errorNoteMin
                          : null,
                    ),
                    const SizedBox(height: 24),

                    // --- INPUT FOTO BUKTI ---
                    Text(
                      AppStrings.labelProofPhoto,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.white : AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (_completionImage == null)
                      GestureDetector(
                        onTap: _showImageSourceDialog,
                        child: Container(
                          height: 200,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.surfaceDark
                                : AppColors.grey100,
                            border: Border.all(
                              color: isDark
                                  ? Colors.grey[700]!
                                  : AppColors.grey400,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.add_a_photo,
                                size: 50,
                                color: AppColors.greyIcon,
                              ),
                              SizedBox(height: 8),
                              Text(
                                AppStrings.tapToTake,
                                style: TextStyle(color: AppColors.greyIcon),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              _completionImage!,
                              height: 250,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: CircleAvatar(
                              backgroundColor: AppColors.white,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: AppColors.secondary,
                                ),
                                onPressed: _showImageSourceDialog,
                              ),
                            ),
                          ),
                        ],
                      ),

                    const SizedBox(height: 40),

                    // --- SUBMIT BUTTON ---
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;
                          if (_completionImage == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(AppStrings.errorNoPhoto),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }

                          final success = await ref
                              .read(editReportControllerProvider.notifier)
                              .markAsCompleted(
                                originalReport: widget.report,
                                completionImage: _completionImage!,
                                officerNote: _noteController.text,
                              );

                          if (success && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(AppStrings.successUpdate),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                            Navigator.popUntil(
                              context,
                              (route) => route.isFirst,
                            );
                          }
                        },
                        icon: const Icon(Icons.check_circle),
                        label: const Text(AppStrings.save),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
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
