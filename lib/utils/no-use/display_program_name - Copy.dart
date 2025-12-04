/// lib/utils/file_utils.dart

/// Returns the current Dart file name (works in debug mode)
String getCurrentFileName() {
  try {
    final frames = StackTrace.current.toString().split('\n');
    final match = RegExp(r'([a-zA-Z0-9_]+\.dart)').firstMatch(frames.first);
    return match?.group(1) ?? 'Unknown file';
  } catch (_) {
    return 'Unknown file';
  }
}
