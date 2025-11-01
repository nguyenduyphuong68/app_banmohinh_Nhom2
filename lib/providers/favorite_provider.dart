import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Provider quản lý danh sách sản phẩm yêu thích ❤️
class FavoriteProvider extends ChangeNotifier {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // Danh sách yêu thích tạm lưu trên RAM
  final List<Map<String, dynamic>> _favorites = [];
  List<Map<String, dynamic>> get favorites => List.unmodifiable(_favorites);

  /// 🔄 Tải danh sách yêu thích từ Firestore
  Future<void> loadFavorites() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final snapshot = await _firestore
        .collection('favorites')
        .doc(user.uid)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .get();

    _favorites
      ..clear()
      ..addAll(snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}));

    notifyListeners();
  }

  /// ❤️ Thêm sản phẩm vào danh sách yêu thích
  Future<void> addToFavorites(Map<String, dynamic> product) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final productId = product['id'] ?? '';
    if (productId.isEmpty) return;

    final ref = _firestore
        .collection('favorites')
        .doc(user.uid)
        .collection('items')
        .doc(productId);

    await ref.set({
      'name': product['name'],
      'image': product['image'],
      'price': product['price'],
      'createdAt': FieldValue.serverTimestamp(),
    });

    _favorites.add(product);
    notifyListeners();
  }

  /// ❌ Xóa sản phẩm khỏi danh sách yêu thích
  Future<void> removeFromFavorites(String productId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('favorites')
        .doc(user.uid)
        .collection('items')
        .doc(productId)
        .delete();

    _favorites.removeWhere((item) => item['id'] == productId);
    notifyListeners();
  }

  /// 🔍 Kiểm tra sản phẩm có trong danh sách yêu thích không
  bool isFavorite(String id) {
    return _favorites.any((item) => item['id'] == id);
  }

  /// Alias cho isFavorite
  bool isFav(String id) => isFavorite(id);

  /// Toggle favorite
  Future<void> toggle(String productId) async {
    if (isFavorite(productId)) {
      await removeFromFavorites(productId);
    } else {
      // Cần tìm thông tin product để thêm
      // Tạm thời chỉ xóa nếu đã có
      await removeFromFavorites(productId);
    }
  }
}
