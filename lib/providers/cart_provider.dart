import 'package:flutter/material.dart';

/// 🛒 Model cho từng sản phẩm trong giỏ hàng
class CartItem {
  final String id;
  final String name;
  final String image;
  final int price;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    this.quantity = 1,
  });
}

/// 🧩 Provider quản lý giỏ hàng
class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  /// 🧮 Tổng tiền
  int get totalPrice => _items.fold(0, (sum, e) => sum + e.price * e.quantity);

  /// 🧮 Tổng số item
  int get totalItems => _items.fold(0, (sum, e) => sum + e.quantity);

  /// ➕ Thêm sản phẩm
  void addItem(CartItem item) {
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(item);
    }
    debugPrint("🛒 Cart: ${_items.length} items");
    notifyListeners();
  }

  /// Alias - thêm từ Product model
  void add(dynamic product) {
    final item = CartItem(
      id: product.id,
      name: product.name,
      image: product.image,
      price: product.price,
    );
    addItem(item);
  }

  /// 🔼 Tăng số lượng
  void increaseQty(String id) {
    final index = _items.indexWhere((e) => e.id == id);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  /// 🔽 Giảm số lượng
  void decreaseQty(String id) {
    final index = _items.indexWhere((e) => e.id == id);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  /// ❌ Xóa sản phẩm
  void removeItem(String id) {
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  /// 🧹 Xóa hết
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
