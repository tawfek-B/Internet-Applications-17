import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_colors.dart';

class AppSnack {
  static void error(String message) => _show(message, isError: true);
  static void success(String message) => _show(message, isError: false);

  static void _show(String message, {required bool isError}) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.rawSnackbar(
      messageText: Text(
        message,
        style: const TextStyle(
          color: AppColors.cream,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      icon: Icon(
        isError ? Icons.error_outline_rounded : Icons.check_circle_outline,
        color: AppColors.cream,
      ),
      backgroundColor: isError ? const Color(0xFFB04A4A) : AppColors.blue,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 3),
    );
  }
}
