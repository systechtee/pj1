/// Returns the Dart file name of the caller (works in debug mode)
String getCallerFileName({int depth = 1}) {
  try {
    final frames = StackTrace.current.toString().split('\n');
    // Pick the frame at the desired depth (1 = caller of this function)
    if (frames.length > depth) {
      final match = RegExp(r'([a-zA-Z0-9_]+\.dart)').firstMatch(frames[depth]);
      return match?.group(1) ?? 'Unknown file';
    }
    return 'Unknown file';
  } catch (_) {
    return 'Unknown file';
  }
}
