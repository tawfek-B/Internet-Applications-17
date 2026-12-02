import 'package:get/get.dart';

import '../core/api_client.dart';
import '../core/app_snack.dart';
import '../core/formatter.dart';
import '../core/session.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import 'home_controller.dart';

class CartController extends GetxController {
  final items = <CartItemModel>[].obs;
  final catalog = <int, ProductModel>{}.obs; // product id -> product
  final totalItems = 0.obs;
  final totalPrice = Rx<num>(0);

  final isLoading = false.obs;
  final hasError = false.obs;
  final isAdding = false.obs;
  final isCheckingOut = false.obs;

  int quantityOf(int productId) => items
      .where((i) => i.productId == productId)
      .fold(0, (sum, i) => sum + i.quantity);

  void reset() {
    items.clear();
    catalog.clear();
    totalItems.value = 0;
    totalPrice.value = 0;
    hasError.value = false;
    isLoading.value = false;
  }

  /// Same shape for /cart and /addToCart responses.
  void _apply(Map<String, dynamic> data) {
    final list =
        ((data['cart'] as List?) ?? [])
            .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
    items.assignAll(list);
    totalItems.value = Fmt.toNum(data['totalItems']).toInt();
    totalPrice.value = Fmt.toNum(data['totalPrice']);
  }

  void _handle(ApiException e) {
    AppSnack.error(e.message);
    if (e.statusCode == 401) Session.end();
  }

  /// Light call used by the home screen to fill the cart badge.
  Future<void> refreshBadge() async {
    try {
      _apply(await ApiClient.get('/cart', auth: true));
    } on ApiException catch (e) {
      _handle(e);
    } catch (_) {
      AppSnack.error('err_unexpected'.tr);
    }
  }

  /// Full load for the cart screen: cart + product catalog in parallel.
  Future<void> load({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    hasError.value = false;
    try {
      final results = await Future.wait([
        ApiClient.get('/cart', auth: true),
        ApiClient.get('/products'),
      ]);
      _apply(results[0]);
      final products = (results[1]['products'] as List).map(
        (e) => ProductModel.fromJson(e as Map<String, dynamic>),
      );
      catalog.assignAll({for (final p in products) p.id: p});
    } on ApiException catch (e) {
      hasError.value = items.isEmpty;
      _handle(e);
    } catch (_) {
      hasError.value = items.isEmpty;
      AppSnack.error('err_unexpected'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> add(int productId, int quantity) async {
    if (isAdding.value) return false;
    isAdding.value = true;
    try {
      final data = await ApiClient.post(
        '/addToCart/$productId',
        body: {'quantity': quantity},
        auth: true,
      );
      _apply(data);
      AppSnack.success('added_to_cart'.tr);
      return true;
    } on ApiException catch (e) {
      _handle(e);
      return false;
    } catch (_) {
      AppSnack.error('err_unexpected'.tr);
      return false;
    } finally {
      isAdding.value = false;
    }
  }

  /// Returns the created order, or null if it failed.
  Future<OrderModel?> checkout() async {
    if (isCheckingOut.value) return null;
    isCheckingOut.value = true;
    try {
      final data = await ApiClient.post('/checkout2', auth: true);
      final order = OrderModel.fromJson(data['order'] as Map<String, dynamic>);

      // the order is placed, so the cart is now empty
      items.clear();
      totalItems.value = 0;
      totalPrice.value = 0;

      // stock changed on the server, so refresh the home list quietly
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().fetch(silent: true);
      }
      return order;
    } on ApiException catch (e) {
      _handle(e);
      return null;
    } catch (_) {
      AppSnack.error('err_unexpected'.tr);
      return null;
    } finally {
      isCheckingOut.value = false;
    }
  }
}
