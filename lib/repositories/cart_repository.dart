import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartRepository {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  Future<void> addItem(String productId, {required int price, required String name, required String image, int qty = 1}) async {
    final ref = _db.collection('carts').doc(_uid).collection('items').doc(productId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (snap.exists) {
        final cur = (snap.data()!['qty'] ?? 0) as int;
        tx.update(ref, {'qty': cur + qty, 'price': price, 'name': name, 'image': image, 'addedAt': FieldValue.serverTimestamp()});
      } else {
        tx.set(ref, {'productId': productId, 'qty': qty, 'price': price, 'name': name, 'image': image, 'addedAt': FieldValue.serverTimestamp()});
      }
    });
  }

  Future<void> updateQty(String productId, int qty) async {
    final ref = _db.collection('carts').doc(_uid).collection('items').doc(productId);
    await ref.update({'qty': qty});
  }

  Future<void> remove(String productId) async {
    final ref = _db.collection('carts').doc(_uid).collection('items').doc(productId);
    await ref.delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamItems() {
    return _db.collection('carts').doc(_uid).collection('items').orderBy('addedAt', descending: true).snapshots();
  }

  Future<void> clear() async {
    final col = _db.collection('carts').doc(_uid).collection('items');
    final snapshot = await col.get();
    final batch = _db.batch();
    for (var d in snapshot.docs) { batch.delete(d.reference); }
    await batch.commit();
  }
}
