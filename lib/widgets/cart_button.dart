import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../core/app_colors.dart';
import '../screens/cart_screen.dart';

class CartButton extends StatelessWidget {
  final Color? background;
  const CartButton({super.key, this.background});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    return Obx(() {
      final n = cart.totalItems.value;
      return IconButton(
        onPressed: () => Get.to(() => const CartScreen()),
        style:
            background == null
                ? null
                : IconButton.styleFrom(backgroundColor: background),
        icon: Badge(
          isLabelVisible: n > 0,
          label: Text(n > 99 ? '99+' : '$n'),
          backgroundColor: AppColors.blue,
          textColor: AppColors.cream,
          child: const Icon(Icons.shopping_cart_outlined),
        ),
      );
    });
  }
}
