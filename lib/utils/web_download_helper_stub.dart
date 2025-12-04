import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

class WebDownloadHelper {
  static Future<void> downloadExcel(List<int> bytes, String fileName) async {
    // Native platforms: save to temp directory and open
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes);
    await OpenFilex.open(file.path);
  }
}
