import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/profile_controller.dart';
import '../core/app_colors.dart';
import '../core/settings_controller.dart';
import '../models/user_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController c = Get.put(ProfileController());
    final SettingsController s = Get.find<SettingsController>();

    return Scaffold(
      appBar: AppBar(title: Text('profile'.tr)),
      body: Obx(() {
        if (c.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.blue),
          );
        }
        final user = c.user.value;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (user != null)
              _UserCard(user: user)
            else
              Center(
                child: TextButton.icon(
                  onPressed: c.loadUser,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text('retry'.tr),
                ),
              ),
            const SizedBox(height: 20),
            _SettingsCard(settings: s),
            const SizedBox(height: 28),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed:
                    c.isLoggingOut.value ? null : () => _confirm(context, c),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon:
                    c.isLoggingOut.value
                        ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.redAccent,
                          ),
                        )
                        : const Icon(Icons.logout_rounded),
                label: Text(
                  'logout'.tr,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _confirm(BuildContext context, ProfileController c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text('logout_title'.tr),
            content: Text('logout_msg'.tr),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text('cancel'.tr),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(
                  'logout'.tr,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ),
    );
    if (ok == true) c.logout();
  }
}

class _UserCard extends StatelessWidget {
  final UserModel user;
  const _UserCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final initial =
        user.name.isNotEmpty ? user.name.characters.first.toUpperCase() : '?';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withOpacity(0.07)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: AppColors.blue,
            child: Text(
              initial,
              style: const TextStyle(
                color: AppColors.cream,
                fontSize: 30,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            user.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            user.email,
            style: TextStyle(color: textColor.withOpacity(0.65)),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.blue.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              user.isAdmin ? 'admin'.tr : 'customer'.tr,
              style: const TextStyle(
                color: AppColors.blue,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final SettingsController settings;
  const _SettingsCard({required this.settings});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withOpacity(0.07)),
      ),
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'settings'.tr,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.language_rounded, color: AppColors.blue),
                const SizedBox(width: 12),
                Text('language'.tr),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('English')),
                  ButtonSegment(value: true, label: Text('العربية')),
                ],
                selected: {settings.isArabic.value},
                onSelectionChanged: (s) => settings.setArabic(s.first),
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: AppColors.blue,
                  selectedForegroundColor: AppColors.cream,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.dark_mode_outlined, color: AppColors.blue),
                const SizedBox(width: 12),
                Expanded(child: Text('dark_mode'.tr)),
                Switch(
                  value: settings.isDark.value,
                  onChanged: settings.setDark,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
