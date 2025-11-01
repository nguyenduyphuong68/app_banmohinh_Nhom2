class CartItem {
  final String productId;
  final String name;
  final String image;
  final int price;
  int qty;

  CartItem({
    required this.productId,
    required this.name,
    required this.image,
    required this.price,
    required this.qty,
  });

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'name': name,
    'image': image,
    'price': price,
    'qty': qty,
  };
}
