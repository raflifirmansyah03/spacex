import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/profile_controller.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());

    return Obx(() {
      if (controller.isLoading.value && controller.profile.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.profile.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 44, color: Colors.red),
                const SizedBox(height: 12),
                Text(
                  controller.errorMessage.value,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: controller.fetchProfile,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        );
      }

      final name =
          controller.profile['name']?.toString() ?? 'Profil pengguna';
      final email = controller.profile['email']?.toString() ?? '';

      final details = controller.profile.entries.where((entry) {
        final key = entry.key.toLowerCase();

        return entry.value != null &&
            key != 'name' &&
            key != 'email' &&
            !key.contains('password') &&
            !key.contains('token') &&
            entry.value is! Map &&
            entry.value is! List;
      }).toList();

      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          // Judul halaman dan tombol muat ulang.
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Account / Profile',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: controller.fetchProfile,
                icon: const Icon(Icons.refresh),
                tooltip: 'Muat ulang profil',
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Informasi utama pengguna.
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    child: Icon(Icons.person_outline, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (email.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(email),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Informasi lain dari respons API.
          const Text(
            'Informasi pengguna',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (details.isEmpty)
            const Card(
              color: Colors.white,
              child: ListTile(
                title: Text('Tidak ada informasi tambahan.'),
              ),
            )
          else
            ...details.map(
              (entry) => Card(
                color: Colors.white,
                child: ListTile(
                  title: Text(_formatLabel(entry.key)),
                  subtitle: Text(entry.value.toString()),
                ),
              ),
            ),

          if (controller.errorMessage.value.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              controller.errorMessage.value,
              style: const TextStyle(color: Colors.red),
            ),
          ],

          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => Get.offAllNamed('/login'),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      );
    });
  }

  String _formatLabel(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}