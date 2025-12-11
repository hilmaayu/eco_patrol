import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EmptyState extends ConsumerWidget {
  final bool isAdmin;

  const EmptyState({super.key, required this.isAdmin});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Hapus RefreshIndicator disini karena sudah ada di parent (DashboardScreen)

    // Gunakan LayoutBuilder untuk mengetahui sisa ruang di layar
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          // Tetap 'AlwaysScrollable' agar fitur Pull-to-Refresh di dashboard tetap jalan
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            // Paksa tinggi konten minimal setinggi sisa layar yang tersedia
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isAdmin ? Icons.admin_panel_settings : Icons.dashboard,
                    size: 80, // Sedikit diperkecil agar proporsional
                    color: Colors.green[300],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isAdmin ? "Belum ada laporan" : "Belum ada laporan Anda",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      isAdmin
                          ? "Tunggu warga membuat laporan pertama"
                          : "Tekan tombol 'Lapor Sampah' di bawah untuk membuat laporan",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
