import 'package:shared_preferences/shared_preferences.dart';

class ConfigManager {
  static const String _keyBaseUrl = "baseUrl";
  static const String _keyCompName = "Comp222Name";
  static String _defaultBaseUrl = "http://systech.my:5129"; // fallback
  static String _defaultCompName = "SYSTECH COMPUTER SDN. BHD."; // fallback
  static String defaultBaseUrl = "http://systech.my:5129"; // fallback

  // Save server config
  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, url);
  }

  // Load server config
  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyBaseUrl) ?? _defaultBaseUrl;
   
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
