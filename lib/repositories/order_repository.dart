import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderRepository {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  String get _uid => _auth.currentUser!.uid;

  Future<void> create(Map<String, dynamic> orderData) async {
    await _db.collection('orders').add({
      ...orderData,
      'userId': _uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> myOrders() {
    return _db.collection('orders').where('userId', isEqualTo: _uid).orderBy('createdAt', descending: true).snapshots();
  }
}
