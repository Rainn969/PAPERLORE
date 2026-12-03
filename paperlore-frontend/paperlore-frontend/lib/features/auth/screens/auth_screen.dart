import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../home/screens/home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final formKey = GlobalKey<FormState>();

  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final nameController = TextEditingController();
  final passwordController = TextEditingController();

  bool isRegister = false;
  bool isLoading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    nameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String errorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final result = isRegister
          ? await ApiService.post(
              '/auth/register',
              body: {
                'username': usernameController.text.trim(),
                'email': emailController.text.trim(),
                'full_name': nameController.text.trim(),
                'password': passwordController.text,
              },
            )
          : await ApiService.post(
              '/auth/login',
              body: {
                'identifier': usernameController.text.trim(),
                'password': passwordController.text,
              },
            );

      if (isRegister) {
        if (!mounted) return;

        setState(() {
          isRegister = false;
          passwordController.clear();
        });

        showMessage('Akun berhasil dibuat. Silakan login.');
        return;
      }

      if (result is! Map || result['token'] == null) {
        throw Exception('Token login tidak ditemukan dari server.');
      }

      final token = result['token'].toString();

      await StorageService.saveToken(token);
      ApiService.setToken(token);

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
        (route) => false,
      );
    } catch (error) {
      if (mounted) showMessage(errorMessage(error));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.gold,
                      size: 48,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'PAPERLORE',
                      style: TextStyle(
                        color: AppColors.ivory,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Discover Stories. Collect Worlds.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 42),
                    Text(
                      isRegister ? 'Create your account' : 'Welcome back',
                      style: const TextStyle(
                        color: AppColors.ivory,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isRegister
                          ? 'Daftar untuk mulai menjelajahi koleksi buku.'
                          : 'Masuk dan temukan cerita berikutnya.',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 28),

                    if (isRegister) ...[
                      AppTextField(
                        controller: nameController,
                        label: 'Nama lengkap',
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: emailController,
                        label: 'Email',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                    ],

                    AppTextField(
                      controller: usernameController,
                      label: isRegister ? 'Username' : 'Username atau email',
                      icon: Icons.account_circle_outlined,
                    ),
                    const SizedBox(height: 16),

                    AppTextField(
                      controller: passwordController,
                      label: 'Password',
                      icon: Icons.lock_outline,
                      obscureText: obscurePassword,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),

                    AppButton(
                      text: isRegister ? 'Create Account' : 'Sign In',
                      isLoading: isLoading,
                      onPressed: submit,
                    ),
                    const SizedBox(height: 18),

                    Center(
                      child: TextButton(
                        onPressed: isLoading
                            ? null
                            : () {
                                setState(() {
                                  isRegister = !isRegister;
                                });
                              },
                        child: Text(
                          isRegister
                              ? 'Sudah punya akun? Sign in'
                              : 'Belum punya akun? Create account',
                          style: const TextStyle(
                            color: AppColors.gold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}