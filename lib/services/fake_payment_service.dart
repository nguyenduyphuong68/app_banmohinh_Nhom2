import 'package:flutter/material.dart';

class FakePaymentService {
  static Future<bool> showPaymentDialog(BuildContext context, int amount) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận thanh toán"),
        content: Text("Tổng tiền: ${_formatVND(amount)}\n\nBạn có muốn thanh toán không?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Hủy")),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Thanh toán")),
        ],
      ),
    );
    if (result == true) {
      await Future.delayed(const Duration(seconds: 1)); // mô phỏng xử lý
      await showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          title: Text("✅ Thành công"),
          content: Text("Đơn hàng của bạn đã được tạo thành công!"),
        ),
      );
      return true;
    }
    return false;
  }

  static String _formatVND(int v) =>
      v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => "${m[1]}.") + " đ";
}
