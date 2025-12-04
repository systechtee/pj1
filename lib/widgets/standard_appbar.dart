import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../global_data.dart';

class StandardAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? fileName;
  final List<Widget>? actions;

  const StandardAppBar({
    Key? key,
    required this.title,
    this.actions,
    this.fileName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final displayFileName = fileName ?? 'Unknown file';

    return PreferredSize(
      preferredSize: const Size.fromHeight(85),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBar(
            centerTitle: false,
            titleSpacing: 0,
            toolbarHeight: 80,
            elevation: 0,
            title: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Company name
                  Text(
                    GlobalData.CompanyName,
                    style: const TextStyle(fontSize: 13, color: Colors.red),
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Database and user info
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
                          text: GlobalData.UserId,
                          style: const TextStyle(fontSize: 13, color: Colors.blue),
                        ),
                        const TextSpan(
                          text: ' ]',
                          style: TextStyle(fontSize: 13, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),

                  // Title with file info dialog
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Current File'),
                          content: Text('Program Name :\n$displayFileName'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                  ),

                  // Testing line below title
                  Text(
                   '[ $displayFileName ]',
                    style: const TextStyle(fontSize: 12, color: Colors.green),
                    overflow: TextOverflow.ellipsis,
                  ),

                ],
              ),
            ),
            actions: actions,
          ),

          // Divider below the AppBar
          const Divider(
            color: Colors.black,
            thickness: 1,
            height: 0,
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(85);
}
