import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/current_user_controller.dart';
import '../controllers/order_details_controller.dart';
import '../core/app_colors.dart';
import '../core/formatter.dart';
import '../core/order_status.dart';
import '../models/order_model.dart';
import '../widgets/product_image.dart';
import '../widgets/state_view.dart';
import '../widgets/status_chip.dart';

class OrderDetailsScreen extends StatefulWidget {
  final int orderId;
  final OrderModel? initial; // shown instantly if we already have it

  const OrderDetailsScreen({super.key, required this.orderId, this.initial});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late final String _tag = 'order-${widget.orderId}';
  late final OrderDetailsController c;
  final CurrentUser _me = Get.find<CurrentUser>();

  @override
  void initState() {
    super.initState();
    c = Get.put(
      OrderDetailsController(widget.orderId, widget.initial),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<OrderDetailsController>(tag: _tag);
    super.dispose();
  }

  Future<void> _pickStatus() async {
    final current = c.order.value?.status;
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (ctx) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'select_status'.tr,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final s in OrderStatus.all)
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        OrderStatus.icon(s),
                        color: OrderStatus.color(s),
                      ),
                      title: Text(
                        OrderStatus.label(s),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing:
                          s == current
                              ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.blue,
                              )
                              : null,
                      onTap: () => Navigator.of(ctx).pop(s),
                    ),
                ],
              ),
            ),
          ),
    );

    if (picked == null || !mounted) return;
    if (picked == OrderStatus.cancelled) {
      final ok = await _confirmCancel();
      if (ok != true) return;
    }
    c.updateStatus(picked);
  }

  Future<bool?> _confirmCancel() => showDialog<bool>(
    context: context,
    builder:
        (ctx) => AlertDialog(
          title: Text('cancel_order_title'.tr),
          content: Text('cancel_order_msg'.tr),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text('back'.tr),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                'cancel_order'.tr,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('order_number'.trParams({'id': '${widget.orderId}'})),
      ),
      body: Obx(() {
        final o = c.order.value;
        if (o == null) {
          return c.hasError.value
              ? StateView(
                icon: Icons.wifi_off_rounded,
                text: 'err_generic'.tr,
                buttonLabel: 'retry'.tr,
                onPressed: c.load,
              )
              : const Center(
                child: CircularProgressIndicator(color: AppColors.blue),
              );
        }
        final customerId = _me.isAdmin ? o.userId : null;

        return RefreshIndicator(
          color: AppColors.blue,
          onRefresh: c.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _StatusCard(status: o.status, customerId: customerId),
              const SizedBox(height: 22),
              Text(
                'items'.tr,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              for (final item in o.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ItemTile(item: item),
                ),
              const SizedBox(height: 6),
              _TotalCard(order: o),
            ],
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        if (!_me.isAdmin || c.order.value == null) {
          return const SizedBox.shrink();
        }
        final busy = c.isUpdating.value;
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: BoxDecoration(
            color: AppColors.card(context),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 54,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: busy ? null : _pickStatus,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: AppColors.cream,
                  disabledBackgroundColor: AppColors.blue.withOpacity(0.5),
                  disabledForegroundColor: AppColors.cream.withOpacity(0.8),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon:
                    busy
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AppColors.cream,
                          ),
                        )
                        : const Icon(Icons.edit_note_rounded),
                label: Text(
                  'change_status'.tr,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final String status;
  final int? customerId;
  const _StatusCard({required this.status, required this.customerId});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withOpacity(0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusChip(status: status, large: true),
              const Spacer(),
              if (customerId != null)
                Text(
                  'customer_id'.trParams({'id': '$customerId'}),
                  style: TextStyle(
                    fontSize: 13,
                    color: textColor.withOpacity(0.65),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          _StatusTracker(status: status),
        ],
      ),
    );
  }
}

class _StatusTracker extends StatelessWidget {
  final String status;
  const _StatusTracker({required this.status});

  static const _steps = [
    OrderStatus.pending,
    OrderStatus.delivering,
    OrderStatus.completed,
  ];

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.cancelled) {
      final color = OrderStatus.color(status);
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline_rounded, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'order_cancelled_msg'.tr,
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }

    final textColor = Theme.of(context).colorScheme.onSurface;
    final current = _steps.indexOf(status);
    final allDone = status == OrderStatus.completed;

    Widget step(int i) {
      final done = i < current || allDone;
      final active = i == current;
      final filled = done || active;
      return SizedBox(
        width: 76,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? AppColors.blue : textColor.withOpacity(0.1),
              ),
              child: Icon(
                done ? Icons.check_rounded : OrderStatus.icon(_steps[i]),
                size: 16,
                color: filled ? AppColors.cream : textColor.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              OrderStatus.label(_steps[i]),
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: filled ? FontWeight.w700 : FontWeight.w500,
                color: filled ? textColor : textColor.withOpacity(0.5),
              ),
            ),
          ],
        ),
      );
    }

    final children = <Widget>[];
    for (var i = 0; i < _steps.length; i++) {
      children.add(step(i));
      if (i < _steps.length - 1) {
        final lit = i < current || allDone;
        children.add(
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 13),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                height: 3,
                decoration: BoxDecoration(
                  color: lit ? AppColors.blue : textColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        );
      }
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

class _ItemTile extends StatelessWidget {
  final OrderItemModel item;
  const _ItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final p = item.product;
    final name =
        p?.name ?? 'unknown_product'.trParams({'id': '${item.productId}'});

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: textColor.withOpacity(0.07)),
      ),
      child: Row(
        children: [
          ProductImage(url: p?.imageUrl ?? '', size: 64, radius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (p != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${'price'.trParams({'price': '${p.price}'})}  ×  ${item.quantity}',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: textColor.withOpacity(0.6),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (p != null)
            Text(
              'price'.trParams({'price': Fmt.amount(item.lineTotal)}),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
        ],
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  final OrderModel order;
  const _TotalCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: textColor.withOpacity(0.07)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'items'.tr,
                style: TextStyle(color: textColor.withOpacity(0.65)),
              ),
              Text(
                '${order.totalItems}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'total'.tr,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'price'.trParams({'price': Fmt.amount(order.totalPrice)}),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.blue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
