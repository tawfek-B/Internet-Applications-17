import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../controllers/current_user_controller.dart';
import '../controllers/notifications_controller.dart';
import '../screens/login_screen.dart';
import 'token_storage.dart';

class Session {
  static bool _ending = false;

  static Future<void> end() async {
    if (_ending) return;
    _ending = true;
    try {
      if (await TokenStorage.read() == null) return; // already logged out
      await TokenStorage.clear();
      if (Get.isRegistered<CartController>()) {
        Get.find<CartController>().reset();
      }
      if (Get.isRegistered<CurrentUser>()) {
        Get.find<CurrentUser>().clear();
      }
      if (Get.isRegistered<NotificationsController>()) {
        Get.find<NotificationsController>().reset();
      }
      Get.offAll(() => const LoginScreen());
    } finally {
      _ending = false;
    }
  }
}
