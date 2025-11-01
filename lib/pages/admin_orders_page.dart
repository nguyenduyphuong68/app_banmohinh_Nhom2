import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  String selectedFilter = 'Tất cả';
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Query query = FirebaseFirestore.instance
        .collection('orders')
        .orderBy('createdAt', descending: true);

    if (selectedFilter != 'Tất cả') {
      query = query.where('status', isEqualTo: selectedFilter);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      appBar: AppBar(
        title: const Text(
          'Quản lý đơn hàng (Admin)',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF222831),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔍 Tìm kiếm theo mã đơn hàng
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Tìm kiếm theo mã đơn hàng',
                hintText: 'Nhập mã đơn hàng...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
            ),
          ),

          // 🔍 Bộ lọc trạng thái
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButtonFormField<String>(
              value: selectedFilter,
              decoration: const InputDecoration(
                labelText: 'Lọc theo trạng thái',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Tất cả', child: Text('Tất cả')),
                DropdownMenuItem(
                  value: 'Đang xử lý',
                  child: Text('Đang xử lý'),
                ),
                DropdownMenuItem(value: 'Đang giao', child: Text('Đang giao')),
                DropdownMenuItem(value: 'Hoàn tất', child: Text('Hoàn tất')),
                DropdownMenuItem(value: 'Đã hủy', child: Text('Đã hủy')),
              ],
              onChanged: (v) => setState(() => selectedFilter = v!),
            ),
          ),

          // 🔄 Danh sách đơn hàng
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: query.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('📭 Không có đơn hàng nào.'));
                }

                // 🔍 Lọc đơn hàng theo mã đơn hàng
                var orders = snapshot.data!.docs;
                if (searchQuery.isNotEmpty) {
                  orders = orders.where((doc) {
                    return doc.id.toLowerCase().contains(searchQuery);
                  }).toList();
                }

                if (orders.isEmpty) {
                  return const Center(
                    child: Text('📭 Không tìm thấy đơn hàng nào phù hợp.'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final doc = orders[index];
                    final data = doc.data() as Map<String, dynamic>;

                    final userEmail = data['userEmail'] ?? 'Không rõ';
                    final total = data['total'] ?? 0;
                    final status = data['status'] ?? 'Đang xử lý';
                    final createdAt = (data['createdAt'] as Timestamp?)
                        ?.toDate();
                    final payment = data['paymentMethod'] ?? 'Tiền mặt';
                    final address = data['address'] ?? '';
                    final phone = data['phone'] ?? '';
                    final items = List<Map<String, dynamic>>.from(
                      data['items'] ?? const [],
                    );

                    // 🎨 Màu trạng thái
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
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                      child: ExpansionTile(
                        leading: const Icon(
                          Icons.receipt_long,
                          color: Color(0xFFE63946),
                        ),
                        title: Text(
                          'Đơn #${doc.id.substring(0, 6)} - $userEmail',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Trạng thái: ',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: statusColor),
                                  ),
                                  child: DropdownButton<String>(
                                    value: status,
                                    dropdownColor: Colors.white,
                                    underline: const SizedBox(),
                                    isDense: true,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'Đang xử lý',
                                        child: Text('Đang xử lý'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Đang giao',
                                        child: Text('Đang giao'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Hoàn tất',
                                        child: Text('Hoàn tất'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Đã hủy',
                                        child: Text('Đã hủy'),
                                      ),
                                    ],
                                    onChanged: (newStatus) async {
                                      if (newStatus == null) return;

                                      try {
                                        // 🔹 Cập nhật Firestore
                                        await FirebaseFirestore.instance
                                            .collection('orders')
                                            .doc(doc.id)
                                            .update({'status': newStatus});

                                        // 🔹 Cập nhật UI ngay
                                        setState(() {
                                          data['status'] = newStatus;
                                        });

                                        // 🔹 Hiện thông báo xác nhận
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '✅ Đã cập nhật trạng thái: $newStatus',
                                            ),
                                            backgroundColor: Colors.green,
                                            duration: const Duration(
                                              seconds: 2,
                                            ),
                                          ),
                                        );
                                      } catch (e) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '❌ Lỗi khi cập nhật: $e',
                                            ),
                                            backgroundColor: Colors.redAccent,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            if (createdAt != null)
                              Text(
                                'Ngày: ${DateFormat('dd/MM/yyyy HH:mm').format(createdAt)}',
                                style: const TextStyle(color: Colors.black54),
                              ),
                          ],
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Divider(),
                                ...items.map(
                                  (item) => ListTile(
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        item['image'] ?? '',
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(Icons.image),
                                      ),
                                    ),
                                    title: Text(item['name'] ?? ''),
                                    subtitle: Text(
                                      '${item['price']} VNĐ × ${item['quantity']}',
                                    ),
                                    trailing: Text(
                                      '${item['price'] * item['quantity']} VNĐ',
                                      style: const TextStyle(
                                        color: Color(0xFFE63946),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const Divider(),
                                Text('📍 Địa chỉ: $address'),
                                Text('📞 SĐT: $phone'),
                                Text('💰 Thanh toán: $payment'),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'Tổng: $total VNĐ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFE63946),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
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
