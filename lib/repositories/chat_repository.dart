import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message.dart';
import '../models/chat_room.dart';

/// Repository xử lý các thao tác với Firebase cho chức năng chat
class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _chatRoomsRef => _firestore.collection('chatRooms');
  CollectionReference get _messagesRef => _firestore.collection('messages');

  /// Tạo hoặc lấy phòng chat cho user
  Future<ChatRoom> getOrCreateChatRoom({
    required String userId,
    required String userName,
    required String userEmail,
  }) async {
    try {
      // Kiểm tra xem user đã có phòng chat chưa
      final querySnapshot = await _chatRoomsRef
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        // Đã có phòng chat, trả về phòng đó
        return ChatRoom.fromFirestore(querySnapshot.docs.first);
      }

      // Chưa có, tạo phòng chat mới
      final newChatRoom = ChatRoom(
        id: '', // Firebase sẽ tự tạo ID
        userId: userId,
        userName: userName,
        userEmail: userEmail,
        lastMessage: 'Cuộc hội thoại mới',
        lastMessageTime: DateTime.now(),
        unreadCount: 0,
        isActive: true,
      );

      final docRef = await _chatRoomsRef.add(newChatRoom.toMap());
      return newChatRoom.copyWith(id: docRef.id);
    } catch (e) {
      throw Exception('Lỗi khi tạo phòng chat: $e');
    }
  }

  /// Lấy danh sách tất cả phòng chat (cho admin)
  Stream<List<ChatRoom>> getAllChatRooms() {
    return _chatRoomsRef
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ChatRoom.fromFirestore(doc))
              .toList();
        });
  }

  /// Lấy phòng chat của một user cụ thể
  Stream<ChatRoom?> getUserChatRoom(String userId) {
    return _chatRoomsRef
        .where('userId', isEqualTo: userId)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return null;
          return ChatRoom.fromFirestore(snapshot.docs.first);
        });
  }

  /// Gửi tin nhắn
  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String senderName,
    required String content,
  }) async {
    try {
      final message = Message(
        id: '', // Firebase sẽ tự tạo
        chatRoomId: chatRoomId,
        senderId: senderId,
        senderName: senderName,
        content: content,
        createdAt: DateTime.now(),
        isRead: false,
      );

      // Thêm tin nhắn vào collection messages
      await _messagesRef.add(message.toMap());

      // Lấy thông tin chatRoom để kiểm tra userId
      final chatRoomDoc = await _chatRoomsRef.doc(chatRoomId).get();
      final chatRoomData = chatRoomDoc.data() as Map<String, dynamic>;
      final roomUserId = chatRoomData['userId'] as String;

      // Chỉ tăng unreadCount nếu người gửi KHÔNG phải là chủ phòng chat
      // (tức là admin gửi tin nhắn cho user)
      final shouldIncrementUnread = senderId != roomUserId;

      // Cập nhật thông tin phòng chat
      final updateData = {
        'lastMessage': content,
        'lastMessageTime': Timestamp.now(),
      };

      // Chỉ cập nhật unreadCount nếu cần tăng
      if (shouldIncrementUnread) {
        updateData['unreadCount'] = FieldValue.increment(1);
      }

      await _chatRoomsRef.doc(chatRoomId).update(updateData);
    } catch (e) {
      throw Exception('Lỗi khi gửi tin nhắn: $e');
    }
  }

  /// Lấy danh sách tin nhắn trong phòng chat
  Stream<List<Message>> getMessages(String chatRoomId) {
    return _messagesRef
        .where('chatRoomId', isEqualTo: chatRoomId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Message.fromFirestore(doc))
              .toList();
        });
  }

  /// Đánh dấu tin nhắn đã đọc
  Future<void> markMessagesAsRead(String chatRoomId, String userId) async {
    try {
      // Lấy tất cả tin nhắn chưa đọc không phải của user hiện tại
      final unreadMessages = await _messagesRef
          .where('chatRoomId', isEqualTo: chatRoomId)
          .where('isRead', isEqualTo: false)
          .where('senderId', isNotEqualTo: userId)
          .get();

      // Đánh dấu đã đọc
      final batch = _firestore.batch();
      for (var doc in unreadMessages.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();

      // Reset số tin nhắn chưa đọc trong phòng chat
      await _chatRoomsRef.doc(chatRoomId).update({'unreadCount': 0});
    } catch (e) {
      throw Exception('Lỗi khi đánh dấu tin nhắn đã đọc: $e');
    }
  }

  /// Đếm tổng số tin nhắn chưa đọc (cho admin)
  /// Admin sẽ thấy tổng số tin nhắn từ users chưa được admin đọc
  Stream<int> getTotalUnreadCount() {
    return _chatRoomsRef.snapshots().map((snapshot) {
      int total = 0;
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        // Chỉ đếm tin nhắn chưa đọc (từ user gửi cho admin)
        total += (data['unreadCount'] ?? 0) as int;
      }
      return total;
    });
  }

  /// Đếm số tin nhắn chưa đọc cho một user cụ thể
  /// User sẽ thấy số tin nhắn từ admin chưa được user đọc
  Stream<int> getUserUnreadCount(String userId) {
    return _chatRoomsRef.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      if (snapshot.docs.isEmpty) return 0;
      final data = snapshot.docs.first.data() as Map<String, dynamic>;
      return (data['unreadCount'] ?? 0) as int;
    });
  }

  /// Xóa phòng chat
  Future<void> deleteChatRoom(String chatRoomId) async {
    try {
      // Xóa tất cả tin nhắn trong phòng chat
      final messages = await _messagesRef
          .where('chatRoomId', isEqualTo: chatRoomId)
          .get();

      final batch = _firestore.batch();
      for (var doc in messages.docs) {
        batch.delete(doc.reference);
      }

      // Xóa phòng chat
      batch.delete(_chatRoomsRef.doc(chatRoomId));
      await batch.commit();
    } catch (e) {
      throw Exception('Lỗi khi xóa phòng chat: $e');
    }
  }
}
