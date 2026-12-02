import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../controllers/product_controller.dart';
import '../core/app_colors.dart';
import '../models/product_model.dart';
import '../widgets/cart_button.dart';
import '../widgets/stock_badge.dart';

class ProductScreen extends StatelessWidget {
  final ProductModel product;
  const ProductScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final ProductController c = Get.put(
      ProductController(product),
      tag: '${product.id}',
    );
    final CartController cart = Get.find<CartController>();

    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final bg = theme.scaffoldBackgroundColor;
    final glass = AppColors.card(context).withOpacity(0.9);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(6),
          child: IconButton(
            onPressed: () => Get.back(),
            style: IconButton.styleFrom(backgroundColor: glass),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: CartButton(background: glass),
          ),
        ],
      ),
      body: Obx(() {
        final p = c.product.value;
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            Hero(
              tag: 'product-image-${p.id}',
              child: CachedNetworkImage(
                imageUrl: p.imageUrl,
                width: double.infinity,
                height: 340,
                fit: BoxFit.cover,
                placeholder:
                    (_, __) => _imagePlaceholder(
                      textColor,
                      const CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.blue,
                      ),
                    ),
                errorWidget:
                    (_, __, ___) => _imagePlaceholder(
                      textColor,
                      Icon(
                        Icons.image_not_supported_outlined,
                        size: 48,
                        color: textColor.withOpacity(0.4),
                      ),
                    ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -28),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            p.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'price'.trParams({'price': '${p.price}'}),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        StockBadge(stock: p.stock),
                        const SizedBox(width: 8),
                        Obx(() {
                          final inCart = cart.quantityOf(p.id);
                          if (inCart == 0) return const SizedBox.shrink();
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: textColor.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'in_cart'.trParams({'count': '$inCart'}),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                    if (p.description.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      Text(
                        'description'.tr,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        p.description,
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.55,
                          color: textColor.withOpacity(0.75),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
      bottomNavigationBar: Obx(() {
        final p = c.product.value;
        final soldOut = p.stock <= 0;
        final busy = cart.isAdding.value;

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
            child: Row(
              children: [
                if (!soldOut) ...[
                  _QtyStepper(
                    value: c.quantity.value,
                    max: p.stock,
                    onMinus: c.decrement,
                    onPlus: c.increment,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed:
                          (soldOut || busy)
                              ? null
                              : () async {
                                final ok = await cart.add(
                                  p.id,
                                  c.quantity.value,
                                );
                                if (ok) c.quantity.value = 1;
                              },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blue,
                        foregroundColor: AppColors.cream,
                        disabledBackgroundColor: AppColors.blue.withOpacity(
                          0.4,
                        ),
                        disabledForegroundColor: AppColors.cream.withOpacity(
                          0.8,
                        ),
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
                              : const Icon(Icons.add_shopping_cart_rounded),
                      label: Text(
                        soldOut ? 'out_of_stock'.tr : 'add_to_cart'.tr,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _imagePlaceholder(Color textColor, Widget child) => Container(
    width: double.infinity,
    height: 340,
    color: textColor.withOpacity(0.06),
    child: Center(child: child),
  );
}

class _QtyStepper extends StatelessWidget {
  final int value;
  final int max;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _QtyStepper({
    required this.value,
    required this.max,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: AppColors.blue.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: value > 1 ? onMinus : null,
            color: AppColors.blue,
            icon: const Icon(Icons.remove_rounded),
          ),
          SizedBox(
            width: 26,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            onPressed: value < max ? onPlus : null,
            color: AppColors.blue,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
