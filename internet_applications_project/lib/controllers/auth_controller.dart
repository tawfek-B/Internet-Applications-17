import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/api_client.dart';
import '../core/app_snack.dart';
import '../core/token_storage.dart';
import '../models/user_model.dart';
import '../screens/home_screen.dart';
import '../services/realtime_service.dart';
import 'current_user_controller.dart';

class AuthController extends GetxController {
  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final Rxn<UserModel> user = Rxn<UserModel>();

  void togglePassword() => obscurePassword.toggle();

  Future<void> login(String email, String password) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final data = await ApiClient.post(
        '/auth/login',
        body: {'email': email.trim(), 'password': password},
      );
      print(data);

      final parsed = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      await TokenStorage.save(data['access_token'] as String);
      user.value = parsed;
      Get.find<CurrentUser>().user.value = parsed;

      AppSnack.success('welcome_user'.trParams({'name': user.value!.name}));
      await RealtimeService().init(
        token: data['access_token'] as String,
        host: "10.0.2.2",
        port: 8080,
        authBaseUrl: "http://10.0.2.2:8000",
      );
      Get.offAll(() => const HomeScreen());
    } on ApiException catch (e) {
      AppSnack.error(e.message);
    } catch (e, st) {
      debugPrint('Login error: $e\n$st');
      AppSnack.error('err_unexpected'.tr);
    } finally {
      isLoading.value = false;
    }
  }
}
