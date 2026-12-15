import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/user.dart';

// Holds the signed-in user and persists it on the device
class Session {
  static User? user;

  static bool get isLoggedIn => user != null;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString('user');
    if (text != null) {
      user = User.fromJson(jsonDecode(text));
    }
  }

  static Future<void> save(User u) async {
    user = u;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'user',
      jsonEncode({
        'id': u.id,
        'fullName': u.fullName,
        'username': u.username,
        'email': u.email,
      }),
    );
  }

  static Future<void> logout() async {
    user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
  }

  static Future<bool> seenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('seenOnboarding') ?? false;
  }

  static Future<void> setSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
  }
}
