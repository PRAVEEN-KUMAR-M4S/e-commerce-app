import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../utils/constants/color.dart';

/// Shows a product image. Falls back to an icon when the URL is empty or fails.
class EAppProductImage extends StatelessWidget {
  const EAppProductImage({
    super.key,
    this.url,
    this.width,
    this.height,
    this.radius = 12,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final double? width;
  final double? height;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final image = (url == null || url!.trim().isEmpty)
        ? _placeholder()
        : Image.network(
            url!,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, __, ___) => _placeholder(),
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Container(
                width: width,
                height: height,
                color: EAppColor.lightGrey,
                child: const Center(
                  child: SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            },
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: width, height: height, child: image),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: EAppColor.lightGrey,
      child: const Center(
        child: Icon(
          Iconsax.shopping_bag,
          color: EAppColor.darkGrey,
          size: 32,
        ),
      ),
    );
  }
}
