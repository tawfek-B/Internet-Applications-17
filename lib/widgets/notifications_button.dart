import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/notifications_controller.dart';
import '../core/app_colors.dart';
import '../screens/notifications_screen.dart';

class NotificationsButton extends StatelessWidget {
  const NotificationsButton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<NotificationsController>();
    return Obx(() {
      final n = c.unreadCount;
      return IconButton(
        onPressed: () => Get.to(() => const NotificationsScreen()),
        icon: Badge(
          isLabelVisible: n > 0,
          label: Text(n > 99 ? '99+' : '$n'),
          backgroundColor: AppColors.blue,
          textColor: AppColors.cream,
          child: const Icon(Icons.notifications_none_rounded),
        ),
      );
    });
  }
}
