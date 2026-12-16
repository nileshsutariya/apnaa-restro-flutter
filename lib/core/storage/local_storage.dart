import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  LocalStorage._();

  static const String _userKey = 'restroprosaas_user';
  static const String _accessTokenKey = 'restroprosaas_access_token';
  static const String _themeKey = 'restroprosaas_theme_mode';
  static const String _langKey = 'restroprosaas_lang';
  static const String _draftsKey = 'RESTROPROSAAS__DRAFTS';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static Future<void> saveUserJson(Map<String, dynamic> user) async {
    await init();
    await _prefs!.setString(_userKey, jsonEncode(user));
  }

  static Map<String, dynamic>? getUserJson() {
    final raw = _prefs?.getString(_userKey);
    if (raw == null || raw.isEmpty || raw == 'undefined') return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveAccessToken(String token) async {
    await init();
    await _prefs!.setString(_accessTokenKey, token);
  }

  static String? getAccessToken() => _prefs?.getString(_accessTokenKey);

  static Future<void> clearSession() async {
    await init();
    await _prefs!.remove(_userKey);
    await _prefs!.remove(_accessTokenKey);
  }

  static Future<void> saveThemeMode(String mode) async {
    await init();
    await _prefs!.setString(_themeKey, mode);
  }

  static String getThemeMode() => _prefs?.getString(_themeKey) ?? 'light';

  static Future<void> saveLanguage(String lang) async {
    await init();
    await _prefs!.setString(_langKey, lang);
  }

  static String getLanguage() => _prefs?.getString(_langKey) ?? 'en';

  static Future<void> saveDrafts(List<Map<String, dynamic>> drafts) async {
    await init();
    await _prefs!.setString(_draftsKey, jsonEncode(drafts));
  }

  static List<Map<String, dynamic>> getDrafts() {
    final raw = _prefs?.getString(_draftsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }
}
