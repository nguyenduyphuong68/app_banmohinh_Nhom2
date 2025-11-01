import 'package:flutter/material.dart';
import '../widgets/cart_icon_badge.dart';

class BasePage extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? drawer;
  final bool showCart;

  const BasePage({
    super.key,
    required this.title,
    required this.body,
    this.drawer,
    this.showCart = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.3,
          ),
        ),
        backgroundColor: const Color(0xFF222831),
        elevation: 4,
        shadowColor: Colors.black26,
        centerTitle: true,
        leading: drawer != null
            ? Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              )
            : null,
        actions: [
          if (showCart)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CartIconBadge(
                onTap: () => Navigator.pushNamed(context, '/cart'),
              ),
            ),
        ],
      ),
      drawer: drawer,
      body: body,
    );
  }
}
