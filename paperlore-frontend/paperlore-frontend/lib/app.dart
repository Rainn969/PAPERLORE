import 'package:flutter/material.dart';
import 'core/services/api_service.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/auth_screen.dart';
import 'features/home/screens/home_screen.dart';

class PaperloreApp extends StatelessWidget {
  const PaperloreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PAPERLORE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AppGate(),
    );
  }
}

class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  bool isLoading = true;
  bool isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    checkSession();
  }

  Future<void> checkSession() async {
    final token = await StorageService.getToken();

    if (token != null) {
      ApiService.setToken(token);

      try {
        await ApiService.get('/auth/me');
        isLoggedIn = true;
      } catch (_) {
        await StorageService.deleteToken();
        ApiService.clearToken();
      }
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return isLoggedIn
        ? const HomeScreen()
        : const AuthScreen();
  }
}