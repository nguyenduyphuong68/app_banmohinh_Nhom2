import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/product_repository.dart';
import '../models/product.dart';

class CatalogProvider extends ChangeNotifier {
  final _repo = ProductRepository();

  List<Product> latestItems = [];
  bool loading = false;

  // 🔍 Filter & search
  String _searchQuery = '';
  String? _selectedBrand;
  bool _hasLoaded = false;

  // 🔹 Danh sách ID yêu thích
  Set<String> favoriteIds = {};

  // Getters
  List<Product> get products => _filteredProducts();
  List<String> get brands => _extractBrands();

  /// Tải danh sách sản phẩm mới nhất
  Future<void> loadLatest() async {
    loading = true;
    notifyListeners();

    latestItems = await _repo.latest(limit: 20);

    await _loadFavorites();

    loading = false;
    notifyListeners();
  }

  /// Tìm kiếm sản phẩm theo từ khóa
  Future<List<Product>> search(String keyword) async {
    final results = await _repo.search(keyword);
    await _loadFavorites();
    return results;
  }

  /// 🔹 Lấy danh sách yêu thích từ Firestore
  Future<void> _loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('favorites')
        .doc(user.uid)
        .collection('items')
        .get();

    favoriteIds = snapshot.docs.map((doc) => doc.id).toSet();
    notifyListeners();
  }

  /// ❤️ Thêm hoặc xóa yêu thích
  Future<void> toggleFavorite(Product product) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = FirebaseFirestore.instance
        .collection('favorites')
        .doc(user.uid)
        .collection('items')
        .doc(product.id);

    if (favoriteIds.contains(product.id)) {
      // ❌ Nếu đã yêu thích → Xóa
      await ref.delete();
      favoriteIds.remove(product.id);
    } else {
      // ✅ Nếu chưa → Thêm
      await ref.set({...product.toMap(), 'createdAt': Timestamp.now()});
      favoriteIds.add(product.id);
    }

    notifyListeners();
  }

  /// Kiểm tra sản phẩm đã yêu thích chưa
  bool isFavorite(String id) => favoriteIds.contains(id);

  /// Load một lần duy nhất
  Future<void> loadOnce() async {
    if (_hasLoaded) return;
    await loadLatest();
    _hasLoaded = true;
  }

  /// Set search query
  void setSearch(String query) {
    _searchQuery = query.toLowerCase();
    notifyListeners();
  }

  /// Set brand filter
  void setBrand(String? brand) {
    _selectedBrand = brand;
    notifyListeners();
  }

  /// Lọc sản phẩm theo search và brand
  List<Product> _filteredProducts() {
    var filtered = latestItems;

    // Lọc theo brand
    if (_selectedBrand != null && _selectedBrand!.isNotEmpty) {
      filtered = filtered.where((p) => p.brand == _selectedBrand).toList();
    }

    // Lọc theo search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((p) {
        final name = p.name.toLowerCase();
        final brand = (p.brand ?? '').toLowerCase();
        final scale = (p.scale ?? '').toLowerCase();
        return name.contains(_searchQuery) ||
            brand.contains(_searchQuery) ||
            scale.contains(_searchQuery);
      }).toList();
    }

    return filtered;
  }

  /// Extract unique brands
  List<String> _extractBrands() {
    final brandSet = <String>{};
    for (var product in latestItems) {
      if (product.brand != null && product.brand!.isNotEmpty) {
        brandSet.add(product.brand!);
      }
    }
    return brandSet.toList()..sort();
  }
}
