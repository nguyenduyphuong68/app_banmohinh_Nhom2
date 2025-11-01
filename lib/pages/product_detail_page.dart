import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 🔥 Dùng watch để giỏ hàng cập nhật real-time
    final cart = context.watch<CartProvider>();

    final Map<String, dynamic> product =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final id = product['id']?.toString() ?? UniqueKey().toString();
    final name = product['name'] ?? 'Không tên';
    final image = product['image'] ?? product['imageUrl'] ?? '';
    final price = (product['price'] ?? 0).toInt();
    final brand = product['brand'] ?? 'Không rõ thương hiệu';
    final rating = (product['rating'] ?? 4.5).toDouble();
    final ratingCount = (product['ratingCount'] ?? 50).toInt();
    final description = product['description'] ??
        'Mô hình xe chi tiết cao, phù hợp trưng bày hoặc sưu tầm.';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      appBar: AppBar(
        title: Text(name, style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF222831),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              image,
              height: 240,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey[200],
                height: 240,
                child: const Icon(Icons.image_not_supported, size: 60),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text(brand, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 20),
              Text(' $rating ($ratingCount lượt)'),
              const Spacer(),
              Text(
                '$price VNĐ',
                style: const TextStyle(
                  fontSize: 18,
                  color: Color(0xFFE63946),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE63946),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Thêm vào giỏ hàng'),
            onPressed: () {
              cart.addItem(
                CartItem(
                  id: id,
                  name: name,
                  image: image,
                  price: price,
                ),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('🛒 Đã thêm vào giỏ hàng')),
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            'Mô tả sản phẩm',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(height: 1.4),
          ),
        ],
      ),
    );
  }
}
