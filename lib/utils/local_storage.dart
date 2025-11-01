
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static Future<void> saveUser(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final allUsers = prefs.getStringList('users') ?? [];
    final userData = jsonEncode({'email': email, 'password': password});
    if (!allUsers.contains(userData)) {
      allUsers.add(userData);
      await prefs.setStringList('users', allUsers);
    }
  }

  static Future<bool> loginUser(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final allUsers = prefs.getStringList('users') ?? [];
    for (final u in allUsers) {
      final data = jsonDecode(u);
      if (data['email'] == email && data['password'] == password) {
        await prefs.setString('currentUser', email);
        return true;
      }
    }
    return false;
  }

  static Future<String?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('currentUser');
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('currentUser');
  }

  static Future<void> saveCart(String email, Map<String, dynamic> cartJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cart_$email', jsonEncode(cartJson));
  }

  static Future<Map<String, dynamic>> loadCart(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('cart_$email');
    if (jsonStr == null) return {};
    return jsonDecode(jsonStr) as Map<String, dynamic>;
  }
}
