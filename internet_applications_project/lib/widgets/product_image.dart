import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/app_colors.dart';

class ProductImage extends StatelessWidget {
  final String url;
  final double size;
  final double radius;

  const ProductImage({
    super.key,
    required this.url,
    this.size = 64,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    Widget box(Widget child) => Container(
      width: size,
      height: size,
      color: textColor.withOpacity(0.06),
      child: Center(child: child),
    );

    final broken = box(
      Icon(
        Icons.image_not_supported_outlined,
        size: size * 0.4,
        color: textColor.withOpacity(0.4),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child:
          url.isEmpty
              ? broken
              : CachedNetworkImage(
                imageUrl: url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                placeholder:
                    (_, __) => box(
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.blue,
                        ),
                      ),
                    ),
                errorWidget: (_, __, ___) => broken,
              ),
    );
  }
}
