/// Returns the relative Dart file path of the caller (with folder/subfolder)
String getCallerFileName({int depth = 1}) {
  try {
    final frames = StackTrace.current.toString().split('\n');

    if (frames.length > depth) {
      final frame = frames[depth];

      // Example frame:
      // #1      MyWidget.build (package:myapp/screens/main_menu.dart:123:45)

      final match = RegExp(r'package:[\w_]+/(lib/)?(.+?\.dart)').firstMatch(frame);

      if (match != null) {
        // Group 2 gives us the path inside lib/
        return match.group(2) ?? 'Unknown file';
      }
    }
    return 'Unknown file';
  } catch (_) {
    return 'Unknown file';
  }
}
