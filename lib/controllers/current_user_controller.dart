import 'package:get/get.dart';

import '../core/api_client.dart';
import '../core/app_snack.dart';
import '../core/session.dart';
import '../models/user_model.dart';

class CurrentUser extends GetxController {
  final user = Rxn<UserModel>();
  bool _busy = false;

  bool get isAdmin => user.value?.isAdmin ?? false;

  void clear() => user.value = null;

  Future<void> ensureLoaded() async {
    if (user.value != null || _busy) return;
    _busy = true;
    try {
      final data = await ApiClient.get('/auth/me', auth: true);
      user.value = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    } on ApiException catch (e) {
      AppSnack.error(e.message);
      if (e.statusCode == 401) Session.end();
    } catch (_) {
      AppSnack.error('err_unexpected'.tr);
    } finally {
      _busy = false;
    }
  }
}
