import 'package:get/get.dart';
import '../core/session.dart';
import '../core/api_client.dart';
import '../core/app_snack.dart';
import '../models/user_model.dart';
import 'current_user_controller.dart';

class ProfileController extends GetxController {
  final user = Rxn<UserModel>();
  final isLoading = true.obs;
  final isLoggingOut = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadUser();
  }

  Future<void> loadUser() async {
    isLoading.value = true;
    try {
      // auth: true is harmless if the endpoint ignores the token
      final data = await ApiClient.get('/auth/me', auth: true);
      user.value = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      Get.find<CurrentUser>().user.value = user.value;
    } on ApiException catch (e) {
      AppSnack.error(e.message);
      if (e.statusCode == 401) await _toLogin();
    } catch (_) {
      AppSnack.error('err_unexpected'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    if (isLoggingOut.value) return;
    isLoggingOut.value = true;
    try {
      final data = await ApiClient.post('/auth/logout', auth: true);
      AppSnack.success(data['message']?.toString() ?? 'logout'.tr);
      await _toLogin();
    } on ApiException catch (e) {
      AppSnack.error(e.message);
      if (e.statusCode == 401) await _toLogin(); // token already invalid
    } catch (_) {
      AppSnack.error('err_unexpected'.tr);
    } finally {
      isLoggingOut.value = false;
    }
  }

  Future<void> _toLogin() => Session.end();
}
