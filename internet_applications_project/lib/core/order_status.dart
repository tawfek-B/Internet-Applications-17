import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_colors.dart';

class OrderStatus {
  static const pending = 'pending';
  static const delivering = 'delivering';
  static const completed = 'completed';
  static const cancelled = 'cancelled';

  static const all = [pending, delivering, completed, cancelled];

  static Color color(String s) {
    switch (s) {
      case pending:
        return Colors.orange;
      case delivering:
        return AppColors.blue;
      case completed:
        return const Color(0xFF4CAF7A);
      case cancelled:
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  static IconData icon(String s) {
    switch (s) {
      case pending:
        return Icons.schedule_rounded;
      case delivering:
        return Icons.local_shipping_outlined;
      case completed:
        return Icons.check_circle_outline_rounded;
      case cancelled:
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline_rounded;
    }
  }

  static String label(String s) {
    switch (s) {
      case pending:
        return 'status_pending'.tr;
      case delivering:
        return 'status_delivering'.tr;
      case completed:
        return 'status_completed'.tr;
      case cancelled:
        return 'status_cancelled'.tr;
      default:
        return s;
    }
  }
}
