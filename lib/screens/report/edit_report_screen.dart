import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/report_model.dart';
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

  // --- Pilih Sumber Gambar ---
  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text('Kamera'),
              onTap: () async {
                Navigator.pop(context);
                final file = await ref
                    .read(editReportControllerProvider.notifier)
                    .pickImage(ImageSource.camera);
                if (file != null) setState(() => _completionImage = file);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text('Galeri'),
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
    // 1. Pantau State Global (Loading/Error)
    final state = ref.watch(editReportControllerProvider);
    final isLoading = state.isLoading;

    // 2. Listener Error
    ref.listen(editReportControllerProvider, (prev, next) {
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
      appBar: AppBar(
        title: const Text('Tandai Selesai'),
        backgroundColor: Colors.green[100],
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memproses laporan...'),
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
                    // --- BAGIAN INFO LAPORAN (READ ONLY) ---
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue[200]!),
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

                    // --- FORM CATATAN PETUGAS ---
                    const Text(
                      'Catatan Petugas',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _noteController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Jelaskan tindakan penanganan...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                      validator: (val) => (val == null || val.length < 5)
                          ? 'Catatan minimal 5 karakter'
                          : null,
                    ),
                    const SizedBox(height: 24),

                    // --- INPUT FOTO BUKTI ---
                    const Text(
                      'Foto Bukti Pengerjaan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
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
                            color: Colors.grey[100],
                            border: Border.all(color: Colors.grey[400]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo,
                                size: 50,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Tap untuk ambil foto",
                                style: TextStyle(color: Colors.grey[600]),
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
                              backgroundColor: Colors.white,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: _showImageSourceDialog,
                                tooltip: "Ganti Foto",
                              ),
                            ),
                          ),
                        ],
                      ),

                    const SizedBox(height: 40),

                    // --- TOMBOL SUBMIT ---
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          // Validasi Form
                          if (!_formKey.currentState!.validate()) return;

                          // Validasi Gambar
                          if (_completionImage == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Foto bukti wajib ada!"),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          // PANGGIL CONTROLLER UNTUK PROSES UPDATE
                          final success = await ref
                              .read(editReportControllerProvider.notifier)
                              .markAsCompleted(
                                originalReport: widget.report,
                                completionImage: _completionImage!,
                                officerNote: _noteController.text,
                              );

                          // Jika Sukses, Navigasi
                          if (success && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Laporan Selesai!"),
                                backgroundColor: Colors.green,
                              ),
                            );
                            Navigator.popUntil(
                              context,
                              (route) => route.isFirst,
                            );
                          }
                        },
                        icon: const Icon(Icons.check_circle),
                        label: const Text("SIMPAN PERUBAHAN"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
