import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ✅ Đổi alias tránh trùng tên
import '../providers/auth_provider.dart' as local_auth;
import '../providers/cart_provider.dart';
import 'product_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<local_auth.AuthProvider>();
    final cart = context.watch<CartProvider>();
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      body: SafeArea(
        child: Column(
          children: [
            // 🔍 Thanh tìm kiếm
            _buildSearchBar(),

            // 📦 Danh sách sản phẩm
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'Chưa có sản phẩm nào',
                        style: TextStyle(color: Colors.black54),
                      ),
                    );
                  }

                  final filtered = docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final name = (data['name'] ?? '')
                        .toString()
                        .toLowerCase()
                        .trim();
                    return name.contains(searchQuery);
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(
                      child: Text(
                        'Không tìm thấy sản phẩm phù hợp',
                        style: TextStyle(color: Colors.black54),
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.68,
                        ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final data =
                          filtered[index].data() as Map<String, dynamic>;
                      final id = filtered[index].id;
                      final name = data['name'] ?? 'Không tên';
                      final price = (data['price'] ?? 0).toInt();
                      final imageUrl = data['image'] ?? data['imageUrl'] ?? '';

                      return _buildProductCard(
                        id: id,
                        name: name,
                        price: price,
                        imageUrl: imageUrl,
                        user: user,
                        cart: cart,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // 👑 Nút thêm sản phẩm (admin)
      floatingActionButton: auth.isAdmin
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Thêm sản phẩm'),
              backgroundColor: const Color(0xFFE63946),
              onPressed: () => Navigator.pushNamed(context, '/home-sell'),
            )
          : null,
    );
  }

  // 🔹 Widget: Thanh tìm kiếm
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, color: Colors.black54),
          hintText: 'Tìm mô hình xe...',
          hintStyle: const TextStyle(color: Colors.black54),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.grey, width: 0.5),
          ),
        ),
        onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
      ),
    );
  }

  // 🔹 Widget: Card sản phẩm
  Widget _buildProductCard({
    required String id,
    required String name,
    required int price,
    required String imageUrl,
    required User? user,
    required CartProvider cart,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ProductDetailPage(),
            settings: RouteSettings(
              arguments: {
                'id': id,
                'name': name,
                'image': imageUrl,
                'price': price,
              },
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🖼️ Ảnh sản phẩm
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: imageUrl.isEmpty
                    ? Container(
                        color: const Color(0xFFF0F0F0),
                        child: const Icon(
                          Icons.image_not_supported,
                          size: 60,
                          color: Colors.grey,
                        ),
                      )
                    : Image.network(
                        imageUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.broken_image, size: 60),
                      ),
              ),
            ),

            // 📄 Nội dung
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$price VNĐ',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE63946),
                    ),
                  ),
                  const SizedBox(height: 6),

                  // 🔘 Nút chức năng
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // ❤️ Nút yêu thích
                      Flexible(
                        child: IconButton(
                          icon: StreamBuilder<DocumentSnapshot>(
                            stream: user == null
                                ? const Stream.empty()
                                : FirebaseFirestore.instance
                                      .collection('favorites')
                                      .doc(user.uid)
                                      .collection('items')
                                      .doc(id)
                                      .snapshots(),
                            builder: (context, favSnap) {
                              final isFav = favSnap.data?.exists ?? false;
                              return Icon(
                                isFav
                                    ? Icons.favorite
                                    : Icons.favorite_border_outlined,
                                color: isFav ? Colors.red : Colors.grey,
                                size: 22,
                              );
                            },
                          ),
                          onPressed: () async {
                            if (user == null) {
                              _showSnack(
                                '⚠️ Vui lòng đăng nhập để thêm yêu thích',
                              );
                              return;
                            }

                            final favRef = FirebaseFirestore.instance
                                .collection('favorites')
                                .doc(user.uid)
                                .collection('items')
                                .doc(id);

                            final favSnap = await favRef.get();
                            if (favSnap.exists) {
                              await favRef.delete();
                              _showSnack(
                                '❌ Đã xóa khỏi yêu thích',
                                isError: true,
                              );
                            } else {
                              await favRef.set({
                                'userId': user.uid,
                                'name': name,
                                'price': price,
                                'image': imageUrl,
                                'createdAt': Timestamp.now(),
                              });
                              _showSnack('❤️ Đã thêm vào yêu thích');
                            }
                          },
                        ),
                      ),

                      // 🛒 Nút giỏ hàng
                      Flexible(
                        child: IconButton(
                          icon: const Icon(
                            Icons.add_shopping_cart,
                            color: Colors.green,
                            size: 22,
                          ),
                          onPressed: () {
                            cart.addItem(
                              CartItem(
                                id: id,
                                name: name,
                                image: imageUrl,
                                price: price,
                              ),
                            );
                            _showSnack('🛒 Đã thêm vào giỏ hàng');
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 SnackBar tiện lợi
  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
