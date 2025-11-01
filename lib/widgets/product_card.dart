import 'package:flutter/material.dart';
import '../models/product.dart';
import 'package:intl/intl.dart';

class ProductCard extends StatelessWidget {
  final Product p;
  final VoidCallback? onTap;
  const ProductCard({super.key, required this.p, this.onTap});

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat('#,##0', 'vi_VN');

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Card(
        color: Colors.white,
        elevation: 3,
        shadowColor: Colors.grey.withOpacity(0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🖼 Ảnh sản phẩm
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: p.image.isEmpty
                    ? Container(
                        color: const Color(0xFFE0E0E0),
                        child: const Icon(Icons.image_not_supported,
                            size: 48, color: Colors.grey),
                      )
                    : Image.network(
                        p.image,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, event) {
                          if (event == null) return child;
                          return const Center(
                              child: CircularProgressIndicator(strokeWidth: 2));
                        },
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey),
                      ),
              ),
            ),

            // 📝 Thông tin sản phẩm
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔤 Tên sản phẩm
                  Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Colors.black87,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // 🏷 Thông tin phụ (hãng, tỉ lệ, loại)
                  if (p.brand != null || p.scale != null || p.type != null)
                    Text(
                      [
                        if (p.brand != null && p.brand!.isNotEmpty) p.brand!,
                        if (p.scale != null && p.scale!.isNotEmpty) p.scale!,
                        if (p.type != null && p.type!.isNotEmpty)
                          p.type!.toUpperCase(),
                      ].join(' • '),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  const SizedBox(height: 6),

                  // ⭐ Đánh giá + 💰 Giá
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        "${(p.rating ?? 4.5).toStringAsFixed(1)} (${p.ratingCount ?? 0})",
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black54),
                      ),
                      const Spacer(),
                      Text(
                        "${format.format(p.price)} đ",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE63946), // 🔴 màu đỏ thương hiệu
                          fontSize: 15,
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
