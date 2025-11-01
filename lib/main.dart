import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'firebase_options.dart';

// 🧩 Providers
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/favorite_provider.dart' as fav;
import 'providers/chat_provider.dart';

// 🧭 Pages
import 'pages/auth_page.dart';
import 'pages/home_shell.dart';
import 'pages/home_sell.dart';
import 'pages/cart_page.dart';
import 'pages/favorite_page.dart';
import 'pages/checkout_page.dart';
import 'pages/orders_page.dart';
import 'pages/search_page.dart';
import 'pages/product_detail_page.dart';
import 'pages/admin_orders_page.dart';
import 'pages/chat_list_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(
          create: (_) => fav.FavoriteProvider(),
        ), // ✅ fix trùng tên
        ChangeNotifierProvider(create: (_) => CatalogProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: MaterialApp(
        title: 'Thế giới mô hình .mobi',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFFE63946),
          scaffoldBackgroundColor: const Color(0xFFF4F4F6),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF222831),
            foregroundColor: Colors.white,
            centerTitle: true,
            titleTextStyle: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),

        // ✅ Routes đầy đủ
        routes: {
          '/home-sell': (_) => const HomeSellPage(),
          '/cart': (_) => const CartPage(),
          '/favorite': (_) => const FavoritePage(),
          '/checkout': (_) => const CheckoutPage(),
          '/orders': (_) => const OrdersPage(),
          '/search': (_) => const SearchPage(),
          '/product-detail': (_) => const ProductDetailPage(),
          '/admin-orders': (_) => const AdminOrdersPage(),
          '/chat': (_) => const ChatListPage(),
        },

        // ✅ Trang mặc định
        home: const AuthGate(),
      ),
    );
  }
}

/// 🔐 Điều hướng tự động theo trạng thái đăng nhập
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<fb.User?>(
      stream: fb.FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData) {
          return const AuthPage(); // Chưa đăng nhập
        }

        return const HomeShell(); // Đã đăng nhập
      },
    );
  }
}
