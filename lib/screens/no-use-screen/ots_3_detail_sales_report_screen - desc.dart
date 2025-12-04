import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart'; // ✅ PDF support
import '../utils/printer_helper.dart';
import '../utils/pdf_helper.dart';
import '../widgets/report_action_buttons.dart'; // 👈 Report action buttons
import '../utils/email_helper.dart'; // For sending email
import '../config_manager.dart';
import 'dart:convert'; // For jsonEncode
import 'dart:io'; // For File (desktop/mobile)
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:path_provider/path_provider.dart'; // For getTemporaryDirectory
import 'package:http/http.dart' as http; // For http.post
import 'package:open_filex/open_filex.dart'; // For opening file on device
import '../utils/web_download_helper_stub.dart'
    if (dart.library.html) '../utils/web_download_helper_web.dart';
import '../global_data.dart';
import '../widgets/standard_appbar.dart';
import '../utils/display_program_name.dart'; // Adjust path if needed

final ddmmyyyy = DateFormat('dd-MM-yyyy'); // Example: 08-11-2025

class ots_3_detail_sales_report_screen extends StatelessWidget {
  final String trancode; // e.g. "02-01-2025"
  final List<dynamic> sales;

  const ots_3_detail_sales_report_screen({
    Key? key,
    required this.trancode,
    required this.sales,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double totalSales = 0;
    int totalInvoices = sales.length;

    for (var item in sales) {
      final amtStr =
          item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0';
      totalSales += double.tryParse(amtStr) ?? 0;
    }

    return Scaffold(
      appBar: StandardAppBar(
        title: "Sales Detail Report",
        fileName: getCallerFileName().replaceAll('.dart', ''),
      ),

      // ✅ Enable horizontal and vertical scrolling
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal, // allow left-right scroll
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 900), // keep table wide
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical, // allow up-down scroll
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // -----------------------------
                // Header
                // -----------------------------
                Center(
                  child: Text(
                    "Sales Detail Report",
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    "Tran No : $trancode",
                    style: const TextStyle(fontSize: 16),
                  ),
                ),

                // -----------------------------
                // Action Buttons
                // -----------------------------
                const SizedBox(height: 8),
                ReportActionButtons(),
                const SizedBox(height: 16),

                // -----------------------------
                // Table Header
                // -----------------------------
                Container(
                  color: Colors.grey[300],
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Row(
                    children: const [
                      Expanded(
                          flex: 2,
                          child: Text("Tran Code",
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                          flex: 2,
                          child: Text("Sold Code",
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                          flex: 5,
                          child: Text("Sold Name / Description",
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                          flex: 2,
                          child: Text("Amount",
                              textAlign: TextAlign.right,
                              style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),

                // -----------------------------
                // Table Rows with CHR(253) splitting
                // -----------------------------
                ...sales.map((item) {
                  final code = item['trancode'] ?? '';
                  final soldCode = item['transoldcode'] ?? '';
                  final soldName = item['transoldname'] ?? '';
                  final descRaw = item['tranSdesc']?.toString() ?? '';

                  // ✅ Split multi-line description by CHR(253)
                  const chr253 = '\u00FD'; // ASCII 253
                  final descParts = descRaw
                      .replaceAll(RegExp(r'\u00FD+'), chr253)
                      .split(chr253)
                      .where((e) => e.trim().isNotEmpty)
                      .toList();

                  final amtStr =
                      item['tranamt']?.toString().replaceAll(',', '').trim() ??
                          '0';
                  final amount = double.tryParse(amtStr) ?? 0;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ✅ First main line
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 6, horizontal: 4),
                        decoration: const BoxDecoration(
                          border:
                              Border(bottom: BorderSide(color: Colors.grey)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 2, child: Text(code)),
                            Expanded(flex: 2, child: Text(soldCode)),
                            Expanded(
                              flex: 5,
                              child: Text(
                                descParts.isNotEmpty
                                    ? descParts[0]
                                    : soldName,
                                softWrap: true,
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                NumberFormat('#,##0.00').format(amount),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ✅ Continuation lines (extra description rows)
                      ...descParts.skip(1).map((desc) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 3, horizontal: 4),
                          decoration: const BoxDecoration(
                            border:
                                Border(bottom: BorderSide(color: Colors.grey)),
                          ),
                          child: Row(
                            children: [
                              const Expanded(flex: 2, child: SizedBox()),
                              const Expanded(flex: 2, child: SizedBox()),
                              Expanded(flex: 5, child: Text(desc)),
                              const Expanded(flex: 2, child: SizedBox()),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  );
                }).toList(),

                const Divider(thickness: 2, height: 24),
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  color: Colors.blue[50],
                  child: Row(
                    children: [
                      const Expanded(
                          flex: 2,
                          child: Text("Total",
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      const Expanded(flex: 2, child: SizedBox()),
                      Expanded(
                          flex: 5,
                          child: Text("Invoices: $totalInvoices",
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                        flex: 2,
                        child: Text(
                          NumberFormat('#,##0.00').format(totalSales),
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
