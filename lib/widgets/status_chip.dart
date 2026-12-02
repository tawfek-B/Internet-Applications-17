import 'package:flutter/material.dart';

import '../core/order_status.dart';

class StatusChip extends StatelessWidget {
  final String status;
  final bool large;
  const StatusChip({super.key, required this.status, this.large = false});

  @override
  Widget build(BuildContext context) {
    final color = OrderStatus.color(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 14 : 10,
        vertical: large ? 8 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(OrderStatus.icon(status), size: large ? 18 : 14, color: color),
          SizedBox(width: large ? 8 : 5),
          Text(
            OrderStatus.label(status),
            style: TextStyle(
              fontSize: large ? 14 : 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
