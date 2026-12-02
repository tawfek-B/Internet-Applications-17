import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/cart_button.dart';
import '../widgets/notifications_button.dart';
import '../widgets/stock_badge.dart';
import 'orders_screen.dart';
import 'product_screen.dart';
import '../controllers/home_controller.dart';
import '../core/app_colors.dart';
import '../models/product_model.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController c = Get.put(HomeController());

    return Scaffold(
      appBar: AppBar(
        title: Text('products'.tr),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const OrdersScreen()),
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          const NotificationsButton(),
          const CartButton(),
          IconButton(
            onPressed: () => Get.to(() => const ProfileScreen()),
            icon: const Icon(Icons.person_outline_rounded),
          ),
        ],
      ),
      body: Obx(() {
        if (c.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.blue),
          );
        }
        if (c.hasError.value || c.products.isEmpty) {
          return _StateView(
            icon:
                c.hasError.value
                    ? Icons.wifi_off_rounded
                    : Icons.inventory_2_outlined,
            text: c.hasError.value ? 'err_generic'.tr : 'no_products'.tr,
            onRetry: c.fetch,
          );
        }
        return RefreshIndicator(
          color: AppColors.blue,
          onRefresh: () => c.fetch(silent: true),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: c.products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder:
                (_, i) => _AppearAnimation(
                  index: i,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap:
                        () =>
                            Get.to(() => ProductScreen(product: c.products[i])),
                    child: _ProductCard(product: c.products[i]),
                  ),
                ),
          ),
        );
      }),
    );
  }
}

class _AppearAnimation extends StatelessWidget {
  final int index;
  final Widget child;
  const _AppearAnimation({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index.clamp(0, 6) * 70),
      curve: Curves.easeOutCubic,
      builder:
          (_, t, c) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 20 * (1 - t)),
              child: c,
            ),
          ),
      child: child,
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: textColor.withOpacity(0.07)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'product-image-${product.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CachedNetworkImage(
                imageUrl: product.imageUrl,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                placeholder:
                    (_, __) => _imageBox(
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.blue,
                        ),
                      ),
                      textColor,
                    ),
                errorWidget:
                    (_, __, ___) => _imageBox(
                      Icon(
                        Icons.image_not_supported_outlined,
                        color: textColor.withOpacity(0.4),
                      ),
                      textColor,
                    ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 100,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: textColor.withOpacity(0.65),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'price'.trParams({'price': '${product.price}'}),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.blue,
                        ),
                      ),
                      StockBadge(stock: product.stock),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageBox(Widget child, Color textColor) => Container(
    width: 100,
    height: 100,
    color: textColor.withOpacity(0.06),
    child: Center(child: child),
  );
}

class _StateView extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onRetry;
  const _StateView({
    required this.icon,
    required this.text,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: AppColors.blue),
          const SizedBox(height: 12),
          Text(text, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.blue,
              side: const BorderSide(color: AppColors.blue),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('retry'.tr),
          ),
        ],
      ),
    );
  }
}
