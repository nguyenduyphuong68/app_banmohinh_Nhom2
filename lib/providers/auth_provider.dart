import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? user;
  bool _isAdmin = false;

  bool get isLoggedIn => user != null;
  bool get isAdmin => _isAdmin;

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    user = firebaseUser;
    if (user != null) {
      final doc = await _db.collection('users').doc(user!.uid).get();
      if (doc.exists) {
        _isAdmin = doc.data()?['isAdmin'] == true;
      } else {
        _isAdmin = false;
      }
    } else {
      _isAdmin = false;
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _db.collection('users').doc(result.user!.uid).set({
      'email': email,
      'isAdmin': false,
      'createdAt': DateTime.now(),
    });
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
