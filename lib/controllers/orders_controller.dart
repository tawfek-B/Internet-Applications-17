import 'package:get/get.dart';

import '../core/api_client.dart';
import '../core/app_snack.dart';
import '../core/session.dart';
import '../models/order_model.dart';
import '../services/realtime_service.dart';
import 'current_user_controller.dart';

class OrdersController extends GetxController {
  final orders = <OrderModel>[].obs;
  final filter = RxnString(); // null = all
  final isLoading = true.obs;
  final hasError = false.obs;

  List<OrderModel> get filtered =>
      filter.value == null
          ? orders.toList()
          : orders.where((o) => o.status == filter.value).toList();

  @override
  void onInit() {
    super.onInit();
    Get.find<CurrentUser>().ensureLoaded();
    fetch();

    RealtimeService().subscribeToAdminOrders((data) {
      fetch(silent: true);
    });
  }

  Future<void> fetch({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    hasError.value = false;
    try {
      final data = await ApiClient.get('/orders', auth: true);
      final list =
          ((data['orders'] as List?) ?? [])
              .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
              .toList()
            ..sort((a, b) => b.id.compareTo(a.id));
      orders.assignAll(list);
    } on ApiException catch (e) {
      hasError.value = orders.isEmpty;
      AppSnack.error(e.message);
      if (e.statusCode == 401) Session.end();
    } catch (_) {
      hasError.value = orders.isEmpty;
      AppSnack.error('err_unexpected'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  /// Keeps the list in sync after the details screen changes a status.
  void updateStatus(int id, String status) {
    final i = orders.indexWhere((o) => o.id == id);
    if (i != -1) orders[i] = orders[i].copyWith(status: status);
  }
}
