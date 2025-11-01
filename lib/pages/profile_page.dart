import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // 🔹 Nếu chưa đăng nhập → hiển thị form đăng nhập
    if (auth.user == null) {
      return const _AuthPrompt(); // ✅ Gọi class bên dưới
    }

    final email = auth.user?.email ?? "(no email)";
    final isAdmin = auth.isAdmin;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tài khoản: $email',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            isAdmin
                ? '👑 Quyền: Quản trị viên'
                : '🧍‍♂️ Quyền: Người dùng thường',
            style: TextStyle(
              color: isAdmin ? Colors.redAccent : Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),

          // 👑 Nếu là admin, thêm nút truy cập trang quản trị
          if (isAdmin)
            Card(
              color: Colors.red.shade50,
              margin: const EdgeInsets.only(bottom: 20),
              child: ListTile(
                leading:
                    const Icon(Icons.admin_panel_settings, color: Colors.red),
                title: const Text('Quản lý đơn hàng (Admin)'),
                subtitle: const Text('Xem và cập nhật trạng thái đơn hàng'),
                onTap: () {
                  Navigator.pushNamed(context, '/admin-orders');
                },
              ),
            ),

          // 🔸 Nút đăng xuất
          Center(
            child: FilledButton.icon(
              onPressed: () => auth.logout(),
              icon: const Icon(Icons.logout),
              label: const Text('Đăng xuất'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade400,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 🧩 Form đăng nhập / đăng ký (hiện khi chưa đăng nhập)
class _AuthPrompt extends StatefulWidget {
  const _AuthPrompt();

  @override
  State<_AuthPrompt> createState() => _AuthPromptState();
}

class _AuthPromptState extends State<_AuthPrompt> {
  final email = TextEditingController();
  final pass = TextEditingController();
  bool _loading = false;

  Future<void> _handleLogin(AuthProvider auth) async {
    setState(() => _loading = true);
    await auth.login(email.text.trim(), pass.text.trim());
    setState(() => _loading = false);
  }

  Future<void> _handleRegister(AuthProvider auth) async {
    setState(() => _loading = true);
    await auth.register(email.text.trim(), pass.text.trim());
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: email,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: pass,
            decoration: const InputDecoration(labelText: 'Mật khẩu'),
            obscureText: true,
          ),
          const SizedBox(height: 20),
          if (_loading) const CircularProgressIndicator(),
          if (!_loading)
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => _handleLogin(auth),
                    child: const Text('Đăng nhập'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _handleRegister(auth),
                    child: const Text('Đăng ký'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
