import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../admin/screens/admin_screen.dart';
import '../../auth/screens/auth_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? user;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final result = await ApiService.get('/auth/me');

      if (!mounted) return;

      setState(() {
        if (result is Map) {
          user = Map<String, dynamic>.from(result);
        }
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  Future<void> logout() async {
    await StorageService.deleteToken();
    ApiService.clearToken();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const AuthScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = user?['full_name']?.toString() ??
        user?['username']?.toString() ??
        'User';

    final username = user?['username']?.toString() ?? '-';
    final email = user?['email']?.toString() ?? '-';
    final role = user?['role']?.toString() ?? 'customer';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            onPressed: loadProfile,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.gold,
              ),
            )
          : user == null
              ? const Center(
                  child: Text(
                    'Profile could not be loaded.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const SizedBox(height: 20),
                    const CircleAvatar(
                      radius: 48,
                      backgroundColor: AppColors.burgundy,
                      child: Icon(
                        Icons.person,
                        color: AppColors.ivory,
                        size: 48,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.ivory,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      role.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.gold,
                        letterSpacing: 2,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 32),
                    profileTile(
                      Icons.account_circle_outlined,
                      'Username',
                      username,
                    ),
                    profileTile(
                      Icons.email_outlined,
                      'Email',
                      email,
                    ),
                    profileTile(
                      Icons.badge_outlined,
                      'Account Role',
                      role,
                    ),
                    const SizedBox(height: 24),
                    if (role.toLowerCase() == 'admin')
                      FilledButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AdminScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.dashboard_outlined),
                        label: const Text('Admin Dashboard'),
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: logout,
                      icon: const Icon(
                        Icons.logout,
                        color: AppColors.danger,
                      ),
                      label: const Text(
                        'Logout',
                        style: TextStyle(color: AppColors.danger),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppColors.border,
                        ),
                        padding: const EdgeInsets.all(15),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget profileTile(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.gold),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.ivory,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}