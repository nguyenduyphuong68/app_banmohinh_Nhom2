import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  String selectedFilter = 'tat_ca';
  bool isAdmin = false;

  final Map<String, String> statusLabels = {
    'tat_ca': 'Tất cả',
    'Đang xử lý': 'Đang xử lý',
    'Đang giao': 'Đang giao',
    'Hoàn tất': 'Hoàn tất',
    'Đã hủy': 'Đã hủy',
  };

  @override
  void initState() {
    super.initState();
    _checkAdmin();
  }

  Future<void> _checkAdmin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final snap = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      setState(() {
        isAdmin = (snap.data()?['role'] == 'admin');
      });
    } catch (e) {
      debugPrint('⚠️ Lỗi kiểm tra quyền admin: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('🔒 Vui lòng đăng nhập để xem đơn hàng.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF222831),
        title: Text(
          isAdmin ? 'Quản lý đơn hàng' : 'Đơn hàng của tôi',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔹 Bộ lọc trạng thái
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: DropdownButtonFormField<String>(
              value: selectedFilter,
              items: statusLabels.entries
                  .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                  .toList(),
              onChanged: (v) => setState(() => selectedFilter = v!),
              decoration: const InputDecoration(
                labelText: 'Lọc theo trạng thái',
                border: OutlineInputBorder(),
              ),
            ),
          ),

          // 🔹 Danh sách đơn hàng
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              key: ValueKey(selectedFilter),
              stream: (() {
                Query query = FirebaseFirestore.instance.collection('orders');

                if (!isAdmin) {
                  query = query.where('userId', isEqualTo: user.uid);
                }

                if (selectedFilter != 'tat_ca') {
                  query = query.where('status', isEqualTo: selectedFilter);
                }

                // ✅ Ưu tiên orderBy theo createdAtServer
                query = query.orderBy('createdAtServer', descending: true);
                return query.snapshots();
              })(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('❌ Lỗi tải dữ liệu: ${snapshot.error}'),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      '📭 Không có đơn hàng nào.',
                      style: TextStyle(color: Colors.black54, fontSize: 16),
                    ),
                  );
                }

                final orders = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final doc = orders[index];
                    final data = doc.data() as Map<String, dynamic>? ?? {};

                    final total = data['total'] ?? 0;
                    final status = (data['status'] ?? 'Đang xử lý') as String;
                    final address = data['address'] ?? 'Không có';
                    final phone = data['phone'] ?? 'Không có';
                    final payment = data['paymentMethod'] ?? 'Tiền mặt';
                    final userEmail = data['userEmail'] ?? '';
                    final items = List<Map<String, dynamic>>.from(data['items'] ?? []);

                    DateTime? date;
                    try {
                      if (data['createdAtServer'] is Timestamp) {
                        date = (data['createdAtServer'] as Timestamp).toDate();
                      } else if (data['createdAt'] is Timestamp) {
                        date = (data['createdAt'] as Timestamp).toDate();
                      }
                    } catch (_) {}

                    Color statusColor;
                    switch (status) {
                      case 'Đang xử lý':
                        statusColor = Colors.orangeAccent;
                        break;
                      case 'Đang giao':
                        statusColor = Colors.blueAccent;
                        break;
                      case 'Hoàn tất':
                        statusColor = Colors.green;
                        break;
                      case 'Đã hủy':
                        statusColor = Colors.redAccent;
                        break;
                      default:
                        statusColor = Colors.grey;
                    }

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ExpansionTile(
                        leading: const Icon(Icons.receipt_long, color: Color(0xFFE63946)),
                        title: Text(
                          'Đơn hàng #${doc.id.substring(0, 6)}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Trạng thái: $status',
                          style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
                        ),
                        children: [
                          if (isAdmin && userEmail.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(left: 16, bottom: 6),
                              child: Text('👤 Người mua: $userEmail',
                                  style: const TextStyle(color: Colors.black54)),
                            ),
                          ...items.map((item) => ListTile(
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    item['image'] ?? '',
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.image_not_supported, color: Colors.grey),
                                  ),
                                ),
                                title: Text(item['name'] ?? ''),
                                subtitle: Text(
                                  '${item['price']} VNĐ × ${item['quantity']}',
                                  style: const TextStyle(color: Colors.black54),
                                ),
                                trailing: Text(
                                  '${item['price'] * item['quantity']} VNĐ',
                                  style: const TextStyle(
                                    color: Color(0xFFE63946),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('📍 Địa chỉ: $address'),
                                Text('📞 SĐT: $phone'),
                                Text('💰 Thanh toán: $payment'),
                                if (date != null)
                                  Text(
                                    '🕒 Ngày: ${date.day}/${date.month}/${date.year}',
                                    style: const TextStyle(color: Colors.black54),
                                  ),
                                const Divider(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Tổng cộng:',
                                        style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text(
                                      '$total VNĐ',
                                      style: const TextStyle(
                                        color: Color(0xFFE63946),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (isAdmin)
                                  DropdownButton<String>(
                                    value: status,
                                    items: statusLabels.keys
                                        .where((s) => s != 'tat_ca')
                                        .map((s) => DropdownMenuItem(
                                              value: s,
                                              child: Text(s),
                                            ))
                                        .toList(),
                                    onChanged: (v) async {
                                      if (v == null) return;
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Xác nhận thay đổi'),
                                          content: Text(
                                              'Bạn có chắc muốn đổi trạng thái đơn hàng thành "$v"?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              child: const Text('Hủy'),
                                            ),
                                            ElevatedButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              child: const Text('Xác nhận'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        await FirebaseFirestore.instance
                                            .collection('orders')
                                            .doc(doc.id)
                                            .update({'status': v});
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                          content: Text('✅ Cập nhật trạng thái: $v'),
                                          backgroundColor: Colors.green,
                                        ));
                                      }
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
