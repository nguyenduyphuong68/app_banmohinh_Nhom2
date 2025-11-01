import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final ctrl = TextEditingController();
  List<Map<String, dynamic>> results = [];
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF222831),
        title: const Text(
          'Tìm kiếm mô hình',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔍 Thanh tìm kiếm
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: ctrl,
              decoration: InputDecoration(
                hintText: 'Nhập tên mô hình cần tìm...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.grey, width: 0.5),
                ),
              ),
              onSubmitted: (query) async {
                setState(() => isLoading = true);
                final data = await catalog.search(query);
                // giả sử search() trả về List<Map<String, dynamic>>
                setState(() {
                  results = List<Map<String, dynamic>>.from(data);
                  isLoading = false;
                });
              },
            ),
          ),

          // 📦 Kết quả tìm kiếm
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : results.isEmpty
                    ? const Center(
                        child: Text(
                          '🔎 Nhập từ khóa để tìm mô hình bạn yêu thích!',
                          style: TextStyle(color: Colors.black54, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.78,
                        ),
                        itemCount: results.length,
                        itemBuilder: (context, i) {
                          final p = results[i];
                          final img = p['image'] ?? p['imageUrl'] ?? '';
                          final name = p['name'] ?? 'Không tên';
                          final price = p['price'] ?? 0;

                          return GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, '/product-detail',
                                  arguments: p);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.2),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Ảnh sản phẩm
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(14)),
                                    child: img.isEmpty
                                        ? Container(
                                            height: 120,
                                            color: const Color(0xFFF0F0F0),
                                            child: const Icon(
                                              Icons.image_not_supported,
                                              color: Colors.grey,
                                              size: 50,
                                            ),
                                          )
                                        : Image.network(
                                            img,
                                            height: 120,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                const Icon(
                                                    Icons.broken_image,
                                                    size: 50),
                                          ),
                                  ),
                                  // Tên và giá
                                  Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black87,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '$price VNĐ',
                                          style: const TextStyle(
                                            color: Color(0xFFE63946),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
