import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageRepository {
  final _st = FirebaseStorage.instance;

  Future<String> uploadProductImage(String productId, File file) async {
    final ref = _st.ref().child('product_images/$productId/${DateTime.now().millisecondsSinceEpoch}.jpg');
    final task = await ref.putFile(file);
    return await task.ref.getDownloadURL();
  }
}
