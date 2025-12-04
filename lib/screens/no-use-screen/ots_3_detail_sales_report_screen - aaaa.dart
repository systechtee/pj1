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

final ddmmyyyy = DateFormat('dd-MM-yyyy');

class ots_3_detail_sales_report_screen extends StatelessWidget {
  final String trancode;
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
      final amtStr = item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0';
      totalSales += double.tryParse(amtStr) ?? 0;
    }

    return Scaffold(
      appBar: StandardAppBar(
        title: "Sales Detail Report",
        fileName: getCallerFileName().replaceAll('.dart', ''),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  "Sales Detail Report",
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  "Tran No : $trancode",
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 8),

              // Report Action Buttons
              ReportActionButtons(),

              const SizedBox(height: 16),

              // Table
              Table(
                defaultColumnWidth: const IntrinsicColumnWidth(),
                border: TableBorder.all(color: Colors.grey),
                children: [
                  // Table Header
                  const TableRow(
                    decoration: BoxDecoration(color: Colors.grey),
                    children: [
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text("Tran Code", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text("Sold Code", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text("Sold Name", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text("Amount", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),

                  // Table Rows
                  ...sales.map((item) {
                    final code = item['trancode'] ?? '';
                    final soldCode = item['transoldcode'] ?? '';
                    final soldName = item['transoldname'] ?? '';
                    final amtStr = item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0';
                    final amount = double.tryParse(amtStr) ?? 0;

                    return TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Text(code),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Text(soldCode),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Text(soldName),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Text(NumberFormat('#,##0.00').format(amount)),
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),

              const SizedBox(height: 16),

              // Total Summary
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.blue[50],
                child: Row(
                  children: [
                    Text("Total Invoices: $totalInvoices", style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 20),
                    Text("Total Sales: ${NumberFormat('#,##0.00').format(totalSales)}",
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
