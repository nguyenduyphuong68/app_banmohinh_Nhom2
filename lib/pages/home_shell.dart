import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

// Providers
import '../providers/auth_provider.dart' as local;
import '../providers/chat_provider.dart';

// Widgets & Pages
import '../widgets/cart_icon_badge.dart';
import 'home_page.dart';
import 'home_sell.dart';
import 'favorite_page.dart';
import 'cart_page.dart' as page;
import 'profile_page.dart';
import 'orders_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int currentIndex = 0;

  // ✅ Bỏ trang SearchPage
  final pages = [
    const HomePage(),
    const FavoritePage(),
    const page.CartPage(),
    const ProfilePage(),
  ];

  final titles = [
    'Thế giới mô hình .mobi',
    'Yêu thích',
    'Giỏ hàng',
    'Tài khoản',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<local.AuthProvider>();
    final user = fb.FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),

      // ---------------------- APP BAR ----------------------
      appBar: AppBar(
        title: Text(
          titles[currentIndex],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF222831),
        elevation: 4,
        shadowColor: Colors.black26,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          if (auth.isAdmin)
            IconButton(
              icon: const Icon(Icons.dashboard_customize, color: Colors.white),
              tooltip: 'Quản lý sản phẩm',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HomeSellPage()),
              ),
            ),
          // 💬 Nút chat với badge
          StreamBuilder<int>(
            stream: auth.isAdmin
                ? context.watch<ChatProvider>().getTotalUnreadCount()
                : context.watch<ChatProvider>().getUserUnreadCount(),
            builder: (context, snapshot) {
              final unreadCount = snapshot.data ?? 0;
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.chat_bubble_outline,
                      color: Colors.white,
                    ),
                    tooltip: 'Tin nhắn',
                    onPressed: () => Navigator.pushNamed(context, '/chat'),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: CartIconBadge(), // 🛒 Badge giỏ hàng tự động cập nhật
          ),
        ],
      ),

      // ---------------------- DRAWER ----------------------
      drawer: Drawer(
        backgroundColor: const Color(0xFF222831),
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF222831)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Color(0xFFE63946),
                    child: Icon(Icons.person, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'Xin chào 👋',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? 'Thế giới mô hình .mobi',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ---------------------- MENU ITEMS ----------------------
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _drawerItem(Icons.home_outlined, 'Trang chủ', 0),
                  _drawerItem(Icons.favorite_border, 'Yêu thích', 1),
                  _drawerItem(Icons.shopping_cart_outlined, 'Giỏ hàng', 2),
                  _drawerItem(Icons.person_outline, 'Tài khoản', 3),

                  const Divider(color: Colors.white30),

                  // 🧾 Lịch sử mua hàng
                  ListTile(
                    leading: const Icon(
                      Icons.receipt_long,
                      color: Colors.white,
                    ),
                    title: const Text(
                      'Lịch sử mua hàng',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const OrdersPage()),
                      );
                    },
                  ),

                  // 💬 Tin nhắn hỗ trợ
                  StreamBuilder<int>(
                    stream: auth.isAdmin
                        ? context.watch<ChatProvider>().getTotalUnreadCount()
                        : context.watch<ChatProvider>().getUserUnreadCount(),
                    builder: (context, snapshot) {
                      final unreadCount = snapshot.data ?? 0;
                      return ListTile(
                        leading: Stack(
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline,
                              color: Colors.white,
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  child: Text(
                                    unreadCount > 99 ? '99+' : '$unreadCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        title: const Text(
                          'Tin nhắn hỗ trợ',
                          style: TextStyle(color: Colors.white),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, '/chat');
                        },
                      );
                    },
                  ),
                ],
              ),
            ),

            const Divider(color: Colors.white24, height: 1),

            // 🚪 Đăng xuất
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.white),
              title: const Text(
                'Đăng xuất',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () async {
                await fb.FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil('/', (r) => false);
                }
              },
            ),
          ],
        ),
      ),

      // ---------------------- BODY ----------------------
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, anim) =>
            FadeTransition(opacity: anim, child: child),
        child: pages[currentIndex],
      ),
    );
  }

  // ---------------------- DRAWER ITEM BUILDER ----------------------
  Widget _drawerItem(IconData icon, String title, int index) {
    final isSelected = index == currentIndex;
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? const Color(0xFFE63946) : Colors.white,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? const Color(0xFFE63946) : Colors.white,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () {
        setState(() => currentIndex = index);
        Navigator.pop(context);
      },
    );
  }
}
