import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/current_user_controller.dart';
import '../controllers/orders_controller.dart';
import '../core/app_colors.dart';
import '../core/formatter.dart';
import '../core/order_status.dart';
import '../models/order_model.dart';
import '../widgets/product_image.dart';
import '../widgets/state_view.dart';
import '../widgets/status_chip.dart';
import 'order_details_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final OrdersController c = Get.put(OrdersController());
    final CurrentUser me = Get.find<CurrentUser>();

    return Scaffold(
      appBar: AppBar(title: Text('orders'.tr)),
      body: Column(
        children: [
          _FilterBar(c: c),
          Expanded(
            child: Obx(() {
              if (c.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.blue),
                );
              }
              if (c.hasError.value) {
                return StateView(
                  icon: Icons.wifi_off_rounded,
                  text: 'err_generic'.tr,
                  buttonLabel: 'retry'.tr,
                  onPressed: c.fetch,
                );
              }
              final admin = me.isAdmin;
              final list = c.filtered;
              if (list.isEmpty) {
                return StateView(
                  icon: Icons.receipt_long_outlined,
                  text: 'no_orders'.tr,
                  buttonLabel: 'retry'.tr,
                  onPressed: c.fetch,
                );
              }
              return RefreshIndicator(
                color: AppColors.blue,
                onRefresh: () => c.fetch(silent: true),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final o = list[i];
                    return _OrderCard(
                      order: o,
                      showCustomer: admin,
                      onTap:
                          () => Get.to(
                            () => OrderDetailsScreen(orderId: o.id, initial: o),
                          ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final OrdersController c;
  const _FilterBar({required this.c});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    Widget chip(String label, bool selected, VoidCallback onTap) => Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: AppColors.blue,
        backgroundColor: AppColors.card(context),
        side: BorderSide(color: textColor.withOpacity(0.1)),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: selected ? AppColors.cream : textColor,
        ),
        onSelected: (_) => onTap(),
      ),
    );

    return SizedBox(
      height: 54,
      child: Obx(() {
        final selected = c.filter.value;
        return ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            chip('all'.tr, selected == null, () => c.filter.value = null),
            for (final s in OrderStatus.all)
              chip(
                OrderStatus.label(s),
                selected == s,
                () => c.filter.value = s,
              ),
          ],
        );
      }),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final bool showCustomer;
  final VoidCallback onTap;

  const _OrderCard({
    required this.order,
    required this.showCustomer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Material(
      color: AppColors.card(context),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: textColor.withOpacity(0.07)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'order_number'.trParams({'id': '${order.id}'}),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  StatusChip(status: order.status),
                ],
              ),
              if (showCustomer) ...[
                const SizedBox(height: 4),
                Text(
                  'customer_id'.trParams({'id': '${order.userId}'}),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: textColor.withOpacity(0.6),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _Thumbs(items: order.items),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'n_items'.trParams({'count': '${order.totalItems}'}),
                    style: TextStyle(color: textColor.withOpacity(0.65)),
                  ),
                  Text(
                    'price'.trParams({'price': Fmt.amount(order.totalPrice)}),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.blue,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumbs extends StatelessWidget {
  final List<OrderItemModel> items;
  const _Thumbs({required this.items});

  static const _max = 4;

  @override
  Widget build(BuildContext context) {
    final shown = items.take(_max).toList();
    final extra = items.length - shown.length;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final i in shown)
          ProductImage(url: i.product?.imageUrl ?? '', size: 48, radius: 10),
        if (extra > 0)
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.blue.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '+$extra',
              style: const TextStyle(
                color: AppColors.blue,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }
}
