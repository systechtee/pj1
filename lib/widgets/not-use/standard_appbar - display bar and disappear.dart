import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../global_data.dart';

class StandardAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? fileName; // optional
  final List<Widget>? actions; // Optional actions

  const StandardAppBar({
    Key? key,
    required this.title,
    this.actions,
    this.fileName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final displayFileName = fileName ?? 'Unknown file';

    return AppBar(
      centerTitle: false,
      titleSpacing: 0,
      toolbarHeight: 80, // matches preferredSize
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
            // 👇 Make title tappable to show popup
            GestureDetector(
              onTap: () => showPopupMessage(context, 'File: $displayFileName'),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      actions: actions,
    );
  }

  // Required for PreferredSizeWidget
  @override
  Size get preferredSize => const Size.fromHeight(80);
}

/// ✅ Helper: show a temporary popup message (toast style)
void showPopupMessage(BuildContext context, String message) {
  final overlay = Overlay.of(context);
  if (overlay == null) return;

  final overlayEntry = OverlayEntry(
    builder: (context) => Positioned(
      top: 100, // adjust vertical position if needed
      left: MediaQuery.of(context).size.width * 0.1,
      width: MediaQuery.of(context).size.width * 0.8,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            message,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );

  overlay.insert(overlayEntry);

  // Remove popup automatically after 2 seconds
  Future.delayed(const Duration(seconds: 2)).then((_) {
    overlayEntry.remove();
  });
}
