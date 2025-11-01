class Product {
  final String id;
  final String name;
  final int price;
  final String image;
  final String? brand;
  final String? scale;
  final String? type;
  final double? rating;
  final int? ratingCount;
  final String? description; // Mô tả sản phẩm

  // Getter alias
  String get imageUrl => image;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    this.brand,
    this.scale,
    this.type,
    this.rating,
    this.ratingCount,
    this.description,
  });

  // 🧭 Firestore → Product
  factory Product.fromMap(Map<String, dynamic> data, String documentId) {
    return Product(
      id: documentId,
      name: data['name'] ?? '',
      price: (data['price'] ?? 0) is int
          ? data['price']
          : int.tryParse(data['price'].toString()) ?? 0,
      image: data['image'] ?? '',
      brand: data['brand'],
      scale: data['scale'],
      type: data['type'],
      rating: (data['rating'] ?? 4.5).toDouble(),
      ratingCount: data['ratingCount'] ?? 0,
      description: data['description'] ?? '',
    );
  }

  // 🧭 Product → Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'image': image,
      'brand': brand,
      'scale': scale,
      'type': type,
      'rating': rating,
      'ratingCount': ratingCount,
      'description': description,
    };
  }
}
