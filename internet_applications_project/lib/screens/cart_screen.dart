import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:internet_applications_project/core/formatter.dart';

import '../controllers/cart_controller.dart';
import '../core/app_colors.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../widgets/state_view.dart';
import 'order_details_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartController c = Get.find<CartController>();

  @override
  void initState() {
    super.initState();
    c.load();
  }

  Future<void> _checkout() async {
    final order = await c.checkout();
    if (order != null) {
      Get.dialog(
        PopScope(canPop: false, child: _OrderSuccessDialog(order: order)),
        barrierDismissible: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('cart'.tr)),
      body: Obx(() {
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
            onPressed: c.load,
          );
        }
        if (c.items.isEmpty) {
          return StateView(
            icon: Icons.shopping_cart_outlined,
            text: 'cart_empty'.tr,
            buttonLabel: 'browse_products'.tr,
            onPressed: () => Get.back(),
          );
        }
        final catalog = Map<int, ProductModel>.of(
          c.catalog,
        ); // tracked snapshot
        return RefreshIndicator(
          color: AppColors.blue,
          onRefresh: () => c.load(silent: true),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: c.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final item = c.items[i];
              return _CartItemCard(
                item: item,
                product: catalog[item.productId],
              );
            },
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        if (c.isLoading.value || c.items.isEmpty) {
          return const SizedBox.shrink();
        }
        return _SummaryBar(c: c, onCheckout: _checkout);
      }),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final ProductModel? product;
  const _CartItemCard({required this.item, required this.product});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final p = product;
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
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child:
                p == null
                    ? _box(
                      Icon(
                        Icons.inventory_2_outlined,
                        color: textColor.withOpacity(0.4),
                      ),
                      textColor,
                    )
                    : CachedNetworkImage(
                      imageUrl: p.imageUrl,
                      width: 76,
                      height: 76,
                      fit: BoxFit.cover,
                      placeholder:
                          (_, __) => _box(
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.blue,
                              ),
                            ),
                            textColor,
                          ),
                      errorWidget:
                          (_, __, ___) => _box(
                            Icon(
                              Icons.image_not_supported_outlined,
                              color: textColor.withOpacity(0.4),
                            ),
                            textColor,
                          ),
                    ),
          ),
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
                  const SizedBox(height: 2),
                  Text(
                    'price'.trParams({'price': '${p.price}'}),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: textColor.withOpacity(0.6),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.blue.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'qty_x'.trParams({'count': '${item.quantity}'}),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.blue,
                        ),
                      ),
                    ),
                    if (p != null)
                      Text(
                        'price'.trParams({
                          'price': Fmt.amount(p.price * item.quantity),
                        }),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(Widget child, Color textColor) => Container(
    width: 76,
    height: 76,
    color: textColor.withOpacity(0.06),
    child: Center(child: child),
  );
}

class _SummaryBar extends StatelessWidget {
  final CartController c;
  final VoidCallback onCheckout;
  const _SummaryBar({required this.c, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'items'.tr,
                    style: TextStyle(color: textColor.withOpacity(0.65)),
                  ),
                  Text(
                    '${c.totalItems.value}',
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
                    'price'.trParams({'price': Fmt.amount(c.totalPrice.value)}),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: c.isCheckingOut.value ? null : onCheckout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    foregroundColor: AppColors.cream,
                    disabledBackgroundColor: AppColors.blue.withOpacity(0.6),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child:
                      c.isCheckingOut.value
                          ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: AppColors.cream,
                            ),
                          )
                          : Text(
                            'checkout'.tr,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderSuccessDialog extends StatelessWidget {
  final OrderModel order;
  const _OrderSuccessDialog({required this.order});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Dialog(
      backgroundColor: AppColors.card(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (_, t, child) => Transform.scale(scale: t, child: child),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.blue.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 48,
                  color: AppColors.blue,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'order_placed'.tr,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'order_number'.trParams({'id': '${order.id}'}),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.blue,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'order_items_count'.trParams({'count': '${order.totalQuantity}'}),
              style: TextStyle(color: textColor.withOpacity(0.65)),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Get.until((route) => route.isFirst),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: AppColors.cream,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text('continue_shopping'.tr, style: const TextStyle()),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () {
                Get.until((route) => route.isFirst);
                Get.to(() => OrderDetailsScreen(orderId: order.id));
              },
              child: Text(
                'view_order'.tr,
                style: const TextStyle(color: AppColors.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
