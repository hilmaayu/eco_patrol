import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../controllers/auth_controller.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).currentUser;
    final authState = ref.watch(authControllerProvider);
    final settingsState = ref.watch(settingsProvider);
    final isDarkMode = settingsState.themeMode == ThemeMode.dark;

    ref.listen(authControllerProvider, (prev, next) {
      if (next is AsyncData && !next.isLoading) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // --- PROFIL USER ---
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: isDarkMode
                      ? Colors.grey[800]
                      : AppColors.primaryLight,
                  child: Text(
                    user?['email']?[0].toUpperCase() ?? "U",
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?['email'] ?? AppStrings.guestUser,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),

                // Badge Role (Admin/Warga)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: user?['role'] == 'admin'
                        ? AppColors.adminBg
                        : AppColors.wargaBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user?['role'] == 'admin'
                        ? AppStrings.roleAdmin
                        : AppStrings.roleWarga, // ✅
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: user?['role'] == 'admin'
                          ? AppColors.adminText
                          : AppColors.wargaText,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
          const Divider(),

          // --- TAMPILAN ---
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              AppStrings.sectionAppearance,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.greyIcon,
              ),
            ),
          ),

          SwitchListTile(
            title: const Text(AppStrings.labelDarkMode),
            subtitle: const Text(AppStrings.subLabelDarkMode),
            secondary: Icon(
              isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: isDarkMode ? Colors.amber : AppColors.greyIcon,
            ),
            value: isDarkMode,
            onChanged: (val) {
              ref.read(settingsProvider.notifier).toggleTheme(val);
            },
          ),

          const Divider(),

          // --- AKUN ---
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              AppStrings.sectionAccount,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.greyIcon,
              ),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text(
              AppStrings.btnLogout,
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: authState.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppColors.error,
                  ),
            onTap: authState.isLoading
                ? null
                : () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
    );
  }
}
