import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductRepository {
  final _col = FirebaseFirestore.instance.collection('products');

  /// 🔹 Lấy danh sách sản phẩm mới nhất
  Future<List<Product>> latest({int limit = 20}) async {
    final snap = await _col.orderBy('createdAt', descending: true).limit(limit).get();
    return snap.docs.map((d) => Product.fromMap(d.data(), d.id)).toList();
  }

  /// 🔹 Tìm kiếm sản phẩm theo tên (case-insensitive)
  Future<List<Product>> search(String keyword) async {
    if (keyword.trim().isEmpty) return [];
    final lowerKeyword = keyword.toLowerCase();

    final snap = await _col.get();
    final filtered = snap.docs.where((d) {
      final data = d.data();
      final name = (data['name'] ?? '').toString().toLowerCase();
      return name.contains(lowerKeyword);
    }).toList();

    return filtered.map((d) => Product.fromMap(d.data(), d.id)).toList();
  }

  /// 🔹 Thêm sản phẩm (admin)
  Future<void> addProduct(Product p) async {
    await _col.add(p.toMap());
  }

  /// 🔹 Xóa sản phẩm
  Future<void> deleteProduct(String id) async {
    await _col.doc(id).delete();
  }

  /// 🔹 Cập nhật sản phẩm
  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    await _col.doc(id).update(data);
  }
}
