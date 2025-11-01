import 'package:flutter/material.dart';

// 📄 Import các trang chính
import '../pages/home_shell.dart';
import '../pages/home_sell.dart';
import '../pages/cart_page.dart';
import '../pages/checkout_page.dart';
import '../pages/profile_page.dart';
import '../pages/favorite_page.dart';
import '../pages/search_page.dart';

class AppRoutes {
  // 🔹 Định nghĩa tên route (tên tĩnh, dễ dùng lại)
  static const home = '/';
  static const admin = '/home-sell';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const profile = '/profile';
  static const favorite = '/favorite';
  static const search = '/search';

  // 🔹 Ánh xạ route → widget tương ứng
  static final Map<String, WidgetBuilder> map = {
    home: (_) => const HomeShell(),
    admin: (_) => const HomeSellPage(),
    cart: (_) => const CartPage(),
    checkout: (_) => const CheckoutPage(),
    profile: (_) => const ProfilePage(),
    favorite: (_) => const FavoritePage(),
    search: (_) => const SearchPage(),
  };
}
