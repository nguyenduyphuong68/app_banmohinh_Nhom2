import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../repositories/order_repository.dart';

class OrderProvider extends ChangeNotifier {
  final _repo = OrderRepository();
  bool placing = false;

  Future<void> createOrder(List<CartItem> items, int total) async {
    placing = true; notifyListeners();
    await _repo.create({
      'items': items.map((e) => e.toMap()).toList(),
      'amount': total,
      'status': 'pending',
      'paymentMethod': 'MOCK',
    });
    placing = false; notifyListeners();
  }
}
