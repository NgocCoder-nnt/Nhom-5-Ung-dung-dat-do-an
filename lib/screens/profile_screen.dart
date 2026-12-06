import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import 'review_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void editProfile() {
    final nameController = TextEditingController(
      text: AuthService.currentName,
    );
    final phoneController = TextEditingController(
      text: AuthService.currentPhone,
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Thông tin cá nhân'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Họ tên'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Số điện thoại'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty &&
                  phoneController.text.trim().isNotEmpty) {
                AuthService.login(
                  nameController.text.trim(),
                  phoneController.text.trim(),
                );
                setState(() {});
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const SizedBox(height: 15),
          const CircleAvatar(
            radius: 48,
            backgroundColor: AppTheme.secondary,
            child: Icon(
              Icons.person,
              size: 55,
              color: AppTheme.text,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              AuthService.currentName,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Center(
            child: Text(
              AuthService.currentPhone,
              style: const TextStyle(color: AppTheme.grey),
            ),
          ),
          const SizedBox(height: 25),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit, color: AppTheme.primary),
                  title: const Text('Chỉnh sửa thông tin'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: editProfile,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.star_outline, color: AppTheme.primary),
                  title: const Text('Đánh giá ứng dụng'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReviewScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline, color: AppTheme.primary),
                  title: const Text('Thông tin ứng dụng'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'Foodie',
                      applicationVersion: '1.0.0',
                      applicationLegalese: 'Ứng dụng đặt đồ ăn – bài tập Flutter',
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Đăng xuất'),
                  onTap: () {
                    AuthService.logout();
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã đăng xuất khỏi tài khoản demo')),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}