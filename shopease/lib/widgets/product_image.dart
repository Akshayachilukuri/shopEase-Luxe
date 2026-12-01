import 'package:flutter/material.dart';

import '../models/product.dart';

class ProductImage extends StatelessWidget {
  final Product product;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.product,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final image = product.img.startsWith('assets/')
        ? Image.asset(
            product.img,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: _fallback,
          )
        : Image.network(
            product.img,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: _fallback,
          );
    return image;
  }

  Widget _fallback(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      alignment: Alignment.center,
      child: Text(product.emoji, style: const TextStyle(fontSize: 40)),
    );
  }
}
