import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoriteRepository {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  String get _uid => _auth.currentUser!.uid;

  Future<void> toggle(String productId) async {
    final ref = _db.collection('favorites').doc(_uid).collection('items').doc(productId);
    final doc = await ref.get();
    if (doc.exists) {
      await ref.delete();
    } else {
      await ref.set({'productId': productId, 'createdAt': FieldValue.serverTimestamp()});
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> stream() {
    return _db.collection('favorites').doc(_uid).collection('items')
      .orderBy('createdAt', descending: true).snapshots();
  }
}
