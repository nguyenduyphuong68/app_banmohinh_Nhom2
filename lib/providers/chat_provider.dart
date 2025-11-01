import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/chat_room.dart';
import '../models/message.dart';
import '../repositories/chat_repository.dart';

/// Provider quản lý trạng thái chat
class ChatProvider with ChangeNotifier {
  final ChatRepository _repository = ChatRepository();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  ChatRoom? _currentChatRoom;
  bool _isLoading = false;
  String? _error;

  ChatRoom? get currentChatRoom => _currentChatRoom;
  bool get isLoading => _isLoading;
  String? get error => _error;
  User? get currentUser => _auth.currentUser;

  /// Tạo hoặc lấy phòng chat cho user hiện tại
  Future<ChatRoom?> getOrCreateUserChatRoom() async {
    final user = _auth.currentUser;
    if (user == null) {
      _error = 'Vui lòng đăng nhập để sử dụng chat';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final chatRoom = await _repository.getOrCreateChatRoom(
        userId: user.uid,
        userName: user.displayName ?? user.email?.split('@').first ?? 'User',
        userEmail: user.email ?? '',
      );

      _currentChatRoom = chatRoom;
      _isLoading = false;
      notifyListeners();
      return chatRoom;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Lấy danh sách tất cả phòng chat (cho admin)
  Stream<List<ChatRoom>> getAllChatRooms() {
    return _repository.getAllChatRooms();
  }

  /// Lấy phòng chat của user hiện tại
  Stream<ChatRoom?> getUserChatRoom() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);
    return _repository.getUserChatRoom(user.uid);
  }

  /// Gửi tin nhắn
  Future<bool> sendMessage(String chatRoomId, String content) async {
    final user = _auth.currentUser;
    if (user == null || content.trim().isEmpty) return false;

    try {
      await _repository.sendMessage(
        chatRoomId: chatRoomId,
        senderId: user.uid,
        senderName: user.displayName ?? user.email?.split('@').first ?? 'User',
        content: content.trim(),
      );
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Lấy danh sách tin nhắn
  Stream<List<Message>> getMessages(String chatRoomId) {
    return _repository.getMessages(chatRoomId);
  }

  /// Đánh dấu tin nhắn đã đọc
  Future<void> markAsRead(String chatRoomId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _repository.markMessagesAsRead(chatRoomId, user.uid);
    } catch (e) {
      debugPrint('Error marking messages as read: $e');
    }
  }

  /// Lấy tổng số tin nhắn chưa đọc (cho admin)
  Stream<int> getTotalUnreadCount() {
    return _repository.getTotalUnreadCount();
  }

  /// Lấy số tin nhắn chưa đọc cho user hiện tại
  Stream<int> getUserUnreadCount() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(0);
    return _repository.getUserUnreadCount(user.uid);
  }

  /// Xóa phòng chat
  Future<bool> deleteChatRoom(String chatRoomId) async {
    try {
      await _repository.deleteChatRoom(chatRoomId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Reset error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
