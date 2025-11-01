import 'cart_item.dart';

class OrderModel {
  final String id;
  final String userId;
  final List<CartItem> items;
  final int amount;
  final String status; // pending, completed, cancelled
  final String paymentMethod; // mock

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.amount,
    required this.status,
    required this.paymentMethod,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'items': items.map((e) => e.toMap()).toList(),
        'amount': amount,
        'status': status,
        'paymentMethod': paymentMethod,
      };

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) => OrderModel(
        id: id,
        userId: map['userId'] ?? '',
        items: (map['items'] as List<dynamic>? ?? [])
            .map((e) => CartItem(
                  productId: e['productId'],
                  name: e['name'],
                  image: e['image'],
                  price: e['price'],
                  qty: e['qty'],
                ))
            .toList(),
        amount: map['amount'] ?? 0,
        status: map['status'] ?? 'pending',
        paymentMethod: map['paymentMethod'] ?? 'mock',
      );
}
