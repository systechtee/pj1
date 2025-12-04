import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../global_data.dart';


/// ✅ Helper to detect the current Dart filename (works only in debug mode)
String getCurrentFileName() {
  try {
    final frames = StackTrace.current.toString().split('\n');
    final match = RegExp(r'([a-zA-Z0-9_]+\.dart)').firstMatch(frames.first);
    return match?.group(1) ?? 'Unknown file';
  } catch (_) {
    return 'Unknown file';
  }
}

class StandardAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions; // Optional actions

  const StandardAppBar({Key? key, required this.title, this.actions}) : super(key: key);

  @override
  Widget build(BuildContext context) {

   // 👇 Call the helper here
    final fileName = getCurrentFileName();

    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            GlobalData.CompanyName,
            style: const TextStyle(fontSize: 13, color: Colors.red),
            overflow: TextOverflow.ellipsis,
          ),
          RichText(
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'Db [ ',
                  style: TextStyle(fontSize: 13, color: Colors.black87),
                ),
                TextSpan(
                  text: GlobalData.DatabaseName,
                  style: const TextStyle(fontSize: 13, color: Colors.blue),
                ),
                const TextSpan(
                  text: ' ] User [ ',
                  style: TextStyle(fontSize: 13, color: Colors.black87),
                ),
                TextSpan(
                  text: GlobalData.UserId ,
                  style: const TextStyle(fontSize: 13, color: Colors.blue),
                ),
                const TextSpan(
                  text: ' ]',
                  style: TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ],
            ),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),

          // ✅ Add filename here
          Text(
            'File: $fileName',
            style: const TextStyle(fontSize: 13, color: Colors.grey),
            overflow: TextOverflow.ellipsis,
          ),

        ],
      ),
      actions: actions,
    );
  }

  // Required for PreferredSizeWidget
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 20);
}
