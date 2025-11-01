import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import '../providers/cart_provider.dart';

class CartIconBadge extends StatelessWidget {
  final VoidCallback? onTap;
  const CartIconBadge({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final count = cart.items.length;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
      child: badges.Badge(
        key: ValueKey<int>(count), // đảm bảo AnimatedSwitcher hoạt động đúng
        position: badges.BadgePosition.topEnd(top: -4, end: -4),
        showBadge: count > 0,
        badgeAnimation: const badges.BadgeAnimation.slide(
          toAnimate: true,
          animationDuration: Duration(milliseconds: 200),
        ),
        badgeStyle: const badges.BadgeStyle(
          badgeColor: Colors.redAccent,
          padding: EdgeInsets.all(5),
        ),
        badgeContent: Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        child: IconButton(
          icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
          tooltip: 'Giỏ hàng của bạn',
          onPressed: onTap ?? () => Navigator.pushNamed(context, '/cart'),
        ),
      ),
    );
  }
}
