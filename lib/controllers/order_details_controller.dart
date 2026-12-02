import 'package:get/get.dart';

import '../core/api_client.dart';
import '../core/app_snack.dart';
import '../core/order_status.dart';
import '../core/session.dart';
import '../models/order_model.dart';
import '../services/realtime_service.dart';
import 'current_user_controller.dart';
import 'home_controller.dart';
import 'orders_controller.dart';

class OrderDetailsController extends GetxController {
  final int orderId;
  final OrderModel? initial;
  OrderDetailsController(this.orderId, this.initial);

  late final order = Rxn<OrderModel>(initial);
  final hasError = false.obs;
  final isUpdating = false.obs;

  @override
  void onInit() {
    super.onInit();
    Get.find<CurrentUser>().ensureLoaded();
    load();

    RealtimeService().subscribeToOrder(orderId, (data) {
      final newStatus = data['status']?.toString();
      if (newStatus != null && order.value != null) {
        order.value = order.value!.copyWith(status: newStatus);

        if (Get.isRegistered<OrdersController>()) {
          Get.find<OrdersController>().updateStatus(orderId, newStatus);
        }
      }
    });
  }

  Future<void> load() async {
    hasError.value = false;
    try {
      final data = await ApiClient.get('/orders/$orderId', auth: true);
      order.value = OrderModel.fromJson(data['order'] as Map<String, dynamic>);
    } on ApiException catch (e) {
      hasError.value = order.value == null;
      AppSnack.error(e.message);
      if (e.statusCode == 401) Session.end();
    } catch (_) {
      hasError.value = order.value == null;
      AppSnack.error('err_unexpected'.tr);
    }
  }

  Future<void> updateStatus(String status) async {
    final current = order.value;
    if (current == null || isUpdating.value || current.status == status) {
      return;
    }
    isUpdating.value = true;
    try {
      final data = await ApiClient.put(
        '/orders/$orderId/status',
        body: {'status': status},
        auth: true,
      );
      order.value = order.value?.copyWith(status: status);

      if (Get.isRegistered<OrdersController>()) {
        Get.find<OrdersController>().updateStatus(orderId, status);
      }
      // cancelling may give stock back, so refresh the home list quietly
      if (status == OrderStatus.cancelled &&
          Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().fetch(silent: true);
      }
      AppSnack.success(data['message']?.toString() ?? 'status_updated'.tr);
    } on ApiException catch (e) {
      AppSnack.error(e.message);
      if (e.statusCode == 401) Session.end();
    } catch (_) {
      AppSnack.error('err_unexpected'.tr);
    } finally {
      isUpdating.value = false;
    }
  }
}
