import 'package:get/get.dart';

import '../core/api_client.dart';
import '../core/app_snack.dart';
import '../models/product_model.dart';

class ProductController extends GetxController {
  final ProductModel initial;
  ProductController(this.initial);

  late final product = initial.obs;
  final quantity = 1.obs;

  @override
  void onInit() {
    super.onInit();
    reload();
  }

  Future<void> reload() async {
    try {
      final data = await ApiClient.get('/products/${initial.id}');
      product.value = ProductModel.fromJson(
        data['product'] as Map<String, dynamic>,
      );
      final stock = product.value.stock;
      if (stock > 0 && quantity.value > stock) quantity.value = stock;
    } on ApiException catch (e) {
      AppSnack.error(e.message);
    } catch (_) {
      AppSnack.error('err_unexpected'.tr);
    }
  }

  void increment() {
    if (quantity.value < product.value.stock) quantity.value++;
  }

  void decrement() {
    if (quantity.value > 1) quantity.value--;
  }
}
