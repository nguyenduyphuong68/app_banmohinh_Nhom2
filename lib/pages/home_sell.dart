import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class HomeSellPage extends StatefulWidget {
  const HomeSellPage({super.key});

  @override
  State<HomeSellPage> createState() => _HomeSellPageState();
}

class _HomeSellPageState extends State<HomeSellPage> {
  final picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      appBar: AppBar(
        title: const Text(
          'Quản lý sản phẩm',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF222831),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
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
                style: TextStyle(color: Colors.black54, fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              final id = docs[i].id;
              final img = data['image'] ?? data['imageUrl'] ?? '';
              final name = data['name'] ?? '(Không tên)';
              final price = data['price'] ?? 0;
              final brand = data['brand'] ?? 'Không rõ';
              final scale = data['scale'] ?? 'N/A';
              final stock = data['stock'] ?? 0;

              return Card(
                color: Colors.white,
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: (img.isEmpty)
                        ? const Icon(Icons.image_not_supported,
                            size: 40, color: Colors.grey)
                        : Image.network(
                            img,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.broken_image,
                              color: Colors.grey,
                              size: 40,
                            ),
                          ),
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$price VNĐ • $brand',
                        style: const TextStyle(
                            color: Color(0xFFE63946),
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Tỷ lệ: $scale • Còn lại: $stock chiếc',
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 13),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    color: Colors.white,
                    icon: const Icon(Icons.more_vert, color: Colors.black87),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showEditDialog(context, id, data);
                      } else if (value == 'delete') {
                        FirebaseFirestore.instance
                            .collection('products')
                            .doc(id)
                            .delete();
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('✏️ Sửa')),
                      PopupMenuItem(value: 'delete', child: Text('🗑️ Xóa')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFE63946),
        icon: const Icon(Icons.add),
        label: const Text('Thêm sản phẩm'),
        onPressed: () => _showAddDialog(context),
      ),
    );
  }

  // 🧩 Thêm sản phẩm
  Future<void> _showAddDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String? imageUrl;
    String? brand;
    String? scale;
    String? type;
    File? imageFile;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('🆕 Thêm sản phẩm mới'),
          backgroundColor: Colors.white,
          content: SingleChildScrollView(
            child: Column(
              children: [
                _buildTextField(nameCtrl, 'Tên sản phẩm', Icons.directions_car),
                _buildTextField(priceCtrl, 'Giá (VNĐ)', Icons.attach_money,
                    keyboardType: TextInputType.number),
                _buildTextField(descCtrl, 'Mô tả', Icons.description,
                    maxLines: 3),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  decoration: _dropStyle('Hãng xe'),
                  items: ['Lamborghini', 'Ferrari', 'BMW', 'Mercedes', 'Porsche']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => brand = v,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  decoration: _dropStyle('Tỷ lệ mô hình'),
                  items: ['1:18', '1:24', '1:32', '1:43']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => scale = v,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  decoration: _dropStyle('Loại mô hình'),
                  items: ['Siêu xe', 'SUV', 'Cổ điển', 'Đua']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => type = v,
                ),
                const SizedBox(height: 12),

                // 🖼 Ảnh xem trước
                InkWell(
                  onTap: () async {
                    final picked =
                        await picker.pickImage(source: ImageSource.gallery);
                    if (picked != null) {
                      setState(() => imageFile = File(picked.path));
                    }
                  },
                  child: Container(
                    height: 160,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F0F0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: imageFile == null
                        ? const Center(
                            child: Text('📸 Chọn hình ảnh sản phẩm'),
                          )
                        : Image.file(imageFile!, fit: BoxFit.cover),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hủy')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE63946),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (nameCtrl.text.isEmpty) return;

                // 📤 Upload ảnh lên Storage
                if (imageFile != null) {
                  final ref = FirebaseStorage.instance
                      .ref()
                      .child('products/${DateTime.now().millisecondsSinceEpoch}.jpg');
                  await ref.putFile(imageFile!);
                  imageUrl = await ref.getDownloadURL();
                }

                await FirebaseFirestore.instance.collection('products').add({
                  'name': nameCtrl.text.trim(),
                  'price': int.tryParse(priceCtrl.text) ?? 0,
                  'description': descCtrl.text.trim(),
                  'brand': brand,
                  'scale': scale,
                  'type': type,
                  'image': imageUrl ?? '',
                  'rating': 4.5,
                  'ratingCount': 100,
                  'stock': 10,
                  'createdAt': FieldValue.serverTimestamp(),
                });
                Navigator.pop(context);
              },
              child: const Text('Thêm'),
            ),
          ],
        ),
      ),
    );
  }

  // ⚙️ Sửa sản phẩm
  Future<void> _showEditDialog(
      BuildContext context, String id, Map<String, dynamic> data) async {
    final nameCtrl = TextEditingController(text: data['name']);
    final priceCtrl =
        TextEditingController(text: data['price']?.toString() ?? '');
    final descCtrl = TextEditingController(text: data['description'] ?? '');

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('✏️ Sửa sản phẩm'),
        backgroundColor: Colors.white,
        content: SingleChildScrollView(
          child: Column(
            children: [
              _buildTextField(nameCtrl, 'Tên sản phẩm', Icons.directions_car),
              _buildTextField(priceCtrl, 'Giá (VNĐ)', Icons.attach_money,
                  keyboardType: TextInputType.number),
              _buildTextField(descCtrl, 'Mô tả sản phẩm', Icons.description,
                  maxLines: 3),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE63946),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('products')
                  .doc(id)
                  .update({
                'name': nameCtrl.text.trim(),
                'price': int.tryParse(priceCtrl.text) ?? 0,
                'description': descCtrl.text.trim(),
              });
              Navigator.pop(context);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  // 🔹 Widget tiện ích
  InputDecoration _dropStyle(String label) => InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      );

  Widget _buildTextField(TextEditingController controller, String label,
      IconData icon,
      {TextInputType keyboardType = TextInputType.text,
      int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFFE63946)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }
}
