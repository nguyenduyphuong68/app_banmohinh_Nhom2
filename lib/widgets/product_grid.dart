import 'package:flutter/material.dart';
import '../models/product.dart';
import 'product_card.dart';

class ProductGrid extends StatelessWidget {
  final List<Product> items;
  final void Function(Product)? onTap;
  const ProductGrid({super.key, required this.items, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .72),
      itemCount: items.length,
      itemBuilder: (_, i) => ProductCard(p: items[i], onTap: () => onTap?.call(items[i])),
    );
  }
}
