import 'package:shared_preferences/shared_preferences.dart';

class ConfigManager {
  static const String _keyBaseUrl = "baseUrl";
  static const String _keyBaseUrl2 = "baseUrl2"; // 👈 new key for Server 2
  static const String _keyCompName = "Comp222Name";

  static String _defaultBaseUrl = "http://systech.my:5129"; // fallback
  static String _defaultBaseUrl2 = "http://backup.systech.my:5129"; // 👈 optional fallback
  static String _defaultCompName = "SYSTECH COMPUTER SDN. BHD."; // fallback
  static String defaultBaseUrl = "http://systech.my:5129"; // fallback

  // Save Server 1 config
  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, url);
  }

  // Load Server 1 config
  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyBaseUrl) ?? _defaultBaseUrl;
  }

  // 🔹 Save Server 2 config
  static Future<void> setBaseUrl2(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl2, url);
  }

  // 🔹 Load Server 2 config
  static Future<String> getBaseUrl2() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyBaseUrl2) ?? _defaultBaseUrl2;
  }

  // -------------------------
  // Save & Load Company Name
  // -------------------------
  static Future<void> setCompName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCompName, name);
  }

  static Future<String> getCompName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCompName) ?? _defaultCompName;
  }
}
