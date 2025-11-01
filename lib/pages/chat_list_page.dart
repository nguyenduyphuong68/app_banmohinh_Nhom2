import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/chat_provider.dart';
import '../providers/auth_provider.dart' as local_auth;
import '../models/chat_room.dart';
import 'chat_detail_page.dart';

/// Trang danh sách các cuộc hội thoại
class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<local_auth.AuthProvider>();
    final chatProvider = context.watch<ChatProvider>();
    final isAdmin = authProvider.isAdmin;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF222831),
        title: const Text(
          'Tin nhắn hỗ trợ',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: isAdmin
          ? _buildAdminView(chatProvider)
          : _buildUserView(chatProvider),
    );
  }

  /// Giao diện cho admin - xem tất cả cuộc hội thoại
  Widget _buildAdminView(ChatProvider chatProvider) {
    return StreamBuilder<List<ChatRoom>>(
      stream: chatProvider.getAllChatRooms(),
      builder: (context, snapshot) {
        // Xử lý lỗi
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 80, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Lỗi: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 14),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                  onPressed: () {
                    // Force rebuild
                    (context as Element).markNeedsBuild();
                  },
                ),
              ],
            ),
          );
        }

        // Đang loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // Không có dữ liệu
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Chưa có cuộc hội thoại nào',
                  style: TextStyle(color: Colors.black54, fontSize: 16),
                ),
              ],
            ),
          );
        }

        final chatRooms = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: chatRooms.length,
          itemBuilder: (context, index) {
            final chatRoom = chatRooms[index];
            return _buildChatRoomCard(context, chatRoom, true);
          },
        );
      },
    );
  }

  /// Giao diện cho user - chỉ xem cuộc hội thoại của mình
  Widget _buildUserView(ChatProvider chatProvider) {
    return StreamBuilder<ChatRoom?>(
      stream: chatProvider.getUserChatRoom(),
      builder: (context, snapshot) {
        // Xử lý lỗi
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 80, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Lỗi: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 14),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                  onPressed: () {
                    // Force rebuild
                    (context as Element).markNeedsBuild();
                  },
                ),
              ],
            ),
          );
        }

        // Đang loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // Nếu chưa có cuộc hội thoại, hiển thị nút tạo mới
        if (!snapshot.hasData || snapshot.data == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.support_agent, size: 80, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'Bạn chưa có cuộc hội thoại nào',
                  style: TextStyle(color: Colors.black54, fontSize: 16),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.chat),
                  label: const Text('Bắt đầu chat với Admin'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF222831),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  onPressed: () async {
                    final chatRoom = await chatProvider
                        .getOrCreateUserChatRoom();
                    if (chatRoom != null && context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatDetailPage(chatRoom: chatRoom),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          );
        }

        final chatRoom = snapshot.data!;
        return Padding(
          padding: const EdgeInsets.all(12),
          child: _buildChatRoomCard(context, chatRoom, false),
        );
      },
    );
  }

  /// Card hiển thị thông tin phòng chat
  Widget _buildChatRoomCard(
    BuildContext context,
    ChatRoom chatRoom,
    bool isAdmin,
  ) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF222831),
          radius: 28,
          child: Icon(
            isAdmin ? Icons.person : Icons.support_agent,
            color: Colors.white,
            size: 28,
          ),
        ),
        title: Text(
          isAdmin ? chatRoom.userName : 'Admin Support',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isAdmin)
              Text(
                chatRoom.userEmail,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            const SizedBox(height: 4),
            Text(
              chatRoom.lastMessage.isEmpty
                  ? 'Chưa có tin nhắn'
                  : chatRoom.lastMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
            ),
            const SizedBox(height: 2),
            Text(
              dateFormat.format(chatRoom.lastMessageTime),
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (chatRoom.unreadCount > 0)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  chatRoom.unreadCount > 99 ? '99+' : '${chatRoom.unreadCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (isAdmin) ...[
              const SizedBox(height: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Xác nhận xóa'),
                      content: const Text(
                        'Bạn có chắc muốn xóa cuộc hội thoại này?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Hủy'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Xóa'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true && context.mounted) {
                    final chatProvider = context.read<ChatProvider>();
                    final success = await chatProvider.deleteChatRoom(
                      chatRoom.id,
                    );
                    if (success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã xóa cuộc hội thoại'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatDetailPage(chatRoom: chatRoom),
            ),
          );
        },
      ),
    );
  }
}
