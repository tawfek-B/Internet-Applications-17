import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/app_colors.dart';

class StockBadge extends StatelessWidget {
  final int stock;
  const StockBadge({super.key, required this.stock});

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String label;
    if (stock <= 0) {
      color = Colors.redAccent;
      label = 'out_of_stock'.tr;
    } else if (stock <= 5) {
      color = Colors.orange;
      label = 'low_stock'.trParams({'count': '$stock'});
    } else {
      color = AppColors.blue;
      label = 'in_stock'.tr;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
