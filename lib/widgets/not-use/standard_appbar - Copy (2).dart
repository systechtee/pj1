import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../global_data.dart';


class StandardAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? fileName; // optional
  final List<Widget>? actions; // Optional actions

  const StandardAppBar({Key? key, required this.title, this.actions,this.fileName,}) : super(key: key);

  @override
  Widget build(BuildContext context) {

   // 👇 Call the helper here
    //final fileName = getCurrentFileName();
    final displayFileName = fileName ?? 'Unknown file';
    return AppBar(
      // 👇 make sure content aligns to top-left, not center
      centerTitle: false,
      titleSpacing: 0,
      toolbarHeight: 80, // 👈 increase height to fit 4 lines
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
        mainAxisAlignment: MainAxisAlignment.center, // 👈 controls vertical placement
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
            'File: $displayFileName',
            style: const TextStyle(fontSize: 13, color: Colors.grey),
            overflow: TextOverflow.ellipsis,
          ),

        ],
       ),
      ),
      actions: actions,
    );
  }

  // Required for PreferredSizeWidget
  @override
 // Size get preferredSize => const Size.fromHeight(kToolbarHeight + 20);
  Size get preferredSize => const Size.fromHeight(80); // 👈 matches toolbarHeight
}
