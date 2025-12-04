import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';

class DeviceInfoHelper {
  static bool isWeb() => kIsWeb;

  static bool isWindows() => !kIsWeb && Platform.isWindows;
  static bool isMacOS() => !kIsWeb && Platform.isMacOS;
  static bool isLinux() => !kIsWeb && Platform.isLinux;

  static bool isAndroid() => !kIsWeb && Platform.isAndroid;
  static bool isIOS() => !kIsWeb && Platform.isIOS;

  // ✅ Mobile = Android or iOS
  static bool isMobile() => isAndroid() || isIOS();

  // ✅ Desktop = Windows / macOS / Linux
  static bool isDesktop() => isWindows() || isMacOS() || isLinux();

  // ✅ Simple tablet detection (based on screen size)
  static bool isTablet(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final shortestSide = size.shortestSide;
    return shortestSide > 600; // over 600dp = tablet (common convention)
  }

  // ✅ Get a readable platform name
  static String platformName(BuildContext context) {
    if (kIsWeb) return 'Web';
    if (isWindows()) return 'Windows';
    if (isMacOS()) return 'macOS';
    if (isLinux()) return 'Linux';
    if (isAndroid()) return isTablet(context) ? 'Android Tablet' : 'Android Phone';
    if (isIOS()) return isTablet(context) ? 'iPad' : 'iPhone';
    return 'Unknown';
  }
}
