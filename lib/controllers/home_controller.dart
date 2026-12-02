import 'package:get/get.dart';
import 'cart_controller.dart';
import '../core/api_client.dart';
import '../core/app_snack.dart';
import '../models/product_model.dart';
import 'notifications_controller.dart';

class HomeController extends GetxController {
  final products = <ProductModel>[].obs;
  final isLoading = true.obs;
  final hasError = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetch();
    Get.find<CartController>().refreshBadge();
    Get.find<NotificationsController>().startPolling();
  }

  /// silent = true is used by pull-to-refresh (no full-screen spinner)
  Future<void> fetch({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    hasError.value = false;
    try {
      final data = await ApiClient.get('/products');
      final list =
          ((data['products'] as List?) ?? [])
              .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
              .toList();
      products.assignAll(list);
    } on ApiException catch (e) {
      hasError.value = products.isEmpty;
      AppSnack.error(e.message);
    } catch (_) {
      hasError.value = products.isEmpty;
      AppSnack.error('err_unexpected'.tr);
    } finally {
      isLoading.value = false;
    }
  }
}
