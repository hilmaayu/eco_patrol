import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../controllers/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final isLoading = state.isLoading;

    // 1. Deteksi Dark Mode
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Warna Input Fill
    final inputFillColor = isDark ? const Color(0xFF2C2C2C) : AppColors.white;
    final hintColor = isDark ? AppColors.grey400 : AppColors.greyIcon;
    final textColor = isDark ? AppColors.white : AppColors.black;

    ref.listen(authControllerProvider, (previous, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.error}: ${next.error}'),
            backgroundColor: AppColors.error,
          ),
        );
      } else if (next is AsyncData && !next.isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.successRegister),
            backgroundColor: AppColors.primary,
          ),
        );
        Navigator.pop(context); // Kembali ke Login setelah sukses
      }
    });

    return Scaffold(
      // Background Scaffold
      backgroundColor: isDark ? AppColors.scaffoldDark : AppColors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SafeArea(
            // Agar aman dari poni layar
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // --- LOGO (Sama seperti Login) ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white, // Selalu putih agar logo jelas
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/icon/icon.png',
                      height: 70,
                      width: 70,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // JUDUL HALAMAN
                  Text(
                    AppStrings.registerTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      // Warna Judul Adaptif
                      color: isDark ? AppColors.white : AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- EMAIL INPUT ---
                  TextFormField(
                    controller: _emailController,
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: AppStrings.emailLabel,
                      labelStyle: TextStyle(color: hintColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: Icon(Icons.email_outlined, color: hintColor),
                      filled: true,
                      fillColor: inputFillColor,
                    ),
                    validator: (val) =>
                        val!.isEmpty ? AppStrings.errorRequired : null,
                  ),
                  const SizedBox(height: 16),

                  // --- PASSWORD INPUT ---
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: AppStrings.passwordLabel,
                      labelStyle: TextStyle(color: hintColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: Icon(Icons.lock_outline, color: hintColor),
                      filled: true,
                      fillColor: inputFillColor,
                    ),
                    validator: (val) =>
                        val!.length < 6 ? AppStrings.errorMinLength : null,
                  ),
                  const SizedBox(height: 16),

                  // --- CONFIRM PASSWORD INPUT ---
                  TextFormField(
                    controller: _confirmController,
                    obscureText: true,
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: AppStrings.confirmPasswordLabel,
                      labelStyle: TextStyle(color: hintColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: Icon(Icons.lock_reset, color: hintColor),
                      filled: true,
                      fillColor: inputFillColor,
                    ),
                    validator: (val) => val != _passwordController.text
                        ? AppStrings.errorPasswordMismatch
                        : null,
                  ),
                  const SizedBox(height: 30),

                  // --- TOMBOL REGISTER ---
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                ref
                                    .read(authControllerProvider.notifier)
                                    .register(
                                      _emailController.text.trim(),
                                      _passwordController.text.trim(),
                                    );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              AppStrings.registerButton,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // --- TOMBOL REDIRECT LOGIN ---
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: RichText(
                      text: TextSpan(
                        text: AppStrings.toLoginText + ' ',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.grey400
                              : AppColors.textGrey,
                          fontSize: 14,
                        ),
                        children: const [
                          TextSpan(
                            text: AppStrings.toLogin2Text,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
