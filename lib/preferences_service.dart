import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService  {
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyNotifications = 'notifications';
  static const String _keyUsername = 'username';
  static const String _keyFontSize = 'font_size';
  static const String _keyLoginCount = 'login_count';
  static const String _keyLastLogin = 'last_login';
 //final SharedPreferences prefs = await SharedPreferences.getInstance();
  // ─── Save ────────────────────────────────────────────────────────────────

  Future<void> setDarkMode(bool value) async {
    final  prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, value);
  }

  Future<void> setNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNotifications, value);
  }

  Future<void> setUsername(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, value);
  }

  Future<void> setFontSize(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyFontSize, value);
  }

  Future<void> incrementLoginCount() async {
    final prefs = await SharedPreferences.getInstance();
    final count = prefs.getInt(_keyLoginCount) ?? 0;
    await prefs.setInt(_keyLoginCount, count + 1);
    await prefs.setString(
      _keyLastLogin,
      DateTime.now().toIso8601String(),
    );
  }

  // ─── Read ────────────────────────────────────────────────────────────────

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  Future<bool> getNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyNotifications) ?? true;
  }

  Future<String> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername) ?? '';
  }

  Future<double> getFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyFontSize) ?? 16.0;
  }

  Future<int> getLoginCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyLoginCount) ?? 0;
  }

  Future<String> getLastLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLastLogin) ?? 'Never';
  }

  // ─── Read all at once ────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getAllPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'dark_mode': prefs.getBool(_keyDarkMode) ?? false,
      'notifications': prefs.getBool(_keyNotifications) ?? true,
      'username': prefs.getString(_keyUsername) ?? '',
      'font_size': prefs.getDouble(_keyFontSize) ?? 16.0,
      'login_count': prefs.getInt(_keyLoginCount) ?? 0,
      'last_login': prefs.getString(_keyLastLogin) ?? 'Never',
    };
  }

  // ─── Clear ───────────────────────────────────────────────────────────────

  Future<void> removeUsername() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUsername);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
