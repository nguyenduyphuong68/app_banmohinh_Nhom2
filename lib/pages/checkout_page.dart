import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final addressCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _placeOrder(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    final cart = context.read<CartProvider>();

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Vui lòng đăng nhập trước khi thanh toán')),
      );
      return;
    }

    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🛒 Giỏ hàng trống')),
      );
      return;
    }

    if (addressCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('📦 Vui lòng nhập đầy đủ địa chỉ và SĐT')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      // 🔹 Chuẩn bị dữ liệu đơn hàng
      final orderData = {
        'userId': user.uid,
        'userEmail': user.email ?? '',
        'address': addressCtrl.text.trim(),
        'phone': phoneCtrl.text.trim(),
        'paymentMethod': 'Tiền mặt khi nhận hàng',
        'status': 'Đang xử lý',
        'total': cart.totalPrice,
        'createdAt': Timestamp.now(), // local timestamp
        'createdAtServer': FieldValue.serverTimestamp(), // server timestamp
        'items': cart.items.map((e) => {
              'id': e.id,
              'name': e.name,
              'price': e.price,
              'quantity': e.quantity,
              'image': e.image.trim(),
            }).toList(),
      };

      // 🔹 Gửi đơn hàng lên Firestore
      await FirebaseFirestore.instance.collection('orders').add(orderData);

      // 🔹 Xóa giỏ hàng
      cart.clearCart();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Đặt hàng thành công!'),
            backgroundColor: Colors.green,
          ),
        );

        // ⏳ Chờ đồng bộ server → đảm bảo OrdersPage thấy đơn mới
        await Future.delayed(const Duration(seconds: 1));

        Navigator.pushReplacementNamed(context, '/orders');
      }
    } catch (e) {
      debugPrint("🔥 Firestore error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Lỗi khi tạo đơn hàng: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Xác nhận thanh toán'),
        backgroundColor: const Color(0xFF222831),
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFFF4F4F6),
      body: cart.items.isEmpty
          ? const Center(child: Text('🛒 Giỏ hàng trống'))
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thông tin giao hàng',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: addressCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Địa chỉ nhận hàng',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Số điện thoại',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 20),

                    // 🧾 Danh sách sản phẩm
                    ListView.builder(
                      itemCount: cart.items.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, i) {
                        final item = cart.items[i];
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              item.image.trim(),
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.image_not_supported, color: Colors.grey),
                            ),
                          ),
                          title: Text(item.name),
                          subtitle: Text('${item.price} VNĐ × ${item.quantity}'),
                          trailing: Text(
                            '${item.price * item.quantity} VNĐ',
                            style: const TextStyle(
                              color: Color(0xFFE63946),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // 💰 Tổng cộng
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tổng cộng:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          '${cart.totalPrice} VNĐ',
                          style: const TextStyle(
                            color: Color(0xFFE63946),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 🔘 Nút xác nhận đặt hàng
                    ElevatedButton.icon(
                      onPressed: _loading ? null : () => _placeOrder(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE63946),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: Text(
                        _loading ? 'Đang xử lý...' : 'Xác nhận đặt hàng',
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
