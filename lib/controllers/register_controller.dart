import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../core/api_client.dart';
import '../core/app_snack.dart';
import '../core/token_storage.dart';
import '../models/user_model.dart';
import '../screens/home_screen.dart';
import 'current_user_controller.dart';

class RegisterController extends GetxController {
  final isLoading = false.obs;

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirmation,
  }) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final data = await ApiClient.post(
        '/auth/register',
        body: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'password_confirmation': confirmation,
        },
      );

      final token = data['access_token'] ?? data['token'];
      final userJson = data['user'];

      if (token is String && userJson is Map<String, dynamic>) {
        // the backend logged the new user in
        final parsed = UserModel.fromJson(userJson);
        await TokenStorage.save(token);
        Get.find<CurrentUser>().user.value = parsed;
        AppSnack.success('welcome_user'.trParams({'name': parsed.name}));
        Get.offAll(() => const HomeScreen());
      } else {
        // account created, but no token: send them back to log in
        AppSnack.success(data['message']?.toString() ?? 'account_created'.tr);
        Get.back(result: email.trim());
      }
    } on ApiException catch (e) {
      AppSnack.error(e.message);
    } catch (e, st) {
      debugPrint('Register error: $e\n$st');
      AppSnack.error('err_unexpected'.tr);
    } finally {
      isLoading.value = false;
    }
  }
}
