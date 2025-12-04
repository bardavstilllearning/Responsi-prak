// controller/auth.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive/hive.dart';
import '../../models/user.dart';

class Auth {
  final Box<User> userBox = Hive.box<User>('Users');

  static const String _keyUsername = 'username';
  static const String _keyIsLogin = 'isLogin';

  Future<void> login(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, username);
    await prefs.setBool(_keyIsLogin, true);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLogin) ?? false;
  }

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLogin, false);
    await prefs.remove(_keyUsername);
  }

  Future<void> register(String username, String password) async {
    final newUser = User(username: username, password: password);
    await userBox.add(newUser);
  }

  Future<bool> isRegistered(String username) async {
    return userBox.values.any((user) => user.username == username);
  }

  Future<bool> validateLogin(String username, String password) async {
    try {
      final user = userBox.values.firstWhere(
        (user) => user.username == username && user.password == password,
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<User?> getUserData(String username) async {
    try {
      return userBox.values.firstWhere((user) => user.username == username);
    } catch (e) {
      return null;
    }
  }
}
