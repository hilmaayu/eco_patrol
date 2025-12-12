import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../controllers/auth_controller.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Pantau auth provider untuk data user
    final user = ref.watch(authProvider).currentUser;

    // Pantau auth controller untuk loading logout
    final authState = ref.watch(authControllerProvider);

    // Listener Logout
    ref.listen(authControllerProvider, (prev, next) {
      if (next is AsyncData && !next.isLoading) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text("Pengaturan")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CircleAvatar(
            radius: 40,
            child: Text(
              user?['email']?[0].toUpperCase() ?? "U",
              style: const TextStyle(fontSize: 24),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              user?['email'] ?? "Tamu",
              style: const TextStyle(fontSize: 18),
            ),
          ),
          const SizedBox(height: 30),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              "Keluar Akun",
              style: TextStyle(color: Colors.red),
            ),
            trailing: authState.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(),
                  )
                : null,
            onTap: authState.isLoading
                ? null
                : () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
    );
  }
}
