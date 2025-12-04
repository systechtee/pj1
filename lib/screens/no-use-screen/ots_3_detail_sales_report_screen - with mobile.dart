import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import '../utils/printer_helper.dart';
import '../utils/pdf_helper.dart';
import '../widgets/report_action_buttons.dart';
import '../utils/email_helper.dart';
import '../config_manager.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import '../utils/web_download_helper_stub.dart'
    if (dart.library.html) '../utils/web_download_helper_web.dart';
import '../global_data.dart';
import '../widgets/standard_appbar.dart';
import '../utils/display_program_name.dart';

final ddmmyyyy = DateFormat('dd-MM-yyyy');

class ots_3_detail_sales_report_screen extends StatelessWidget {
  final String trancode;
  final List<dynamic> sales;

  const ots_3_detail_sales_report_screen({
    Key? key,
    required this.trancode,
    required this.sales,
  }) : super(key: key);

  double _parseAmount(dynamic val) {
    return double.tryParse(val?.toString().replaceAll(',', '').trim() ?? '0') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    double totalSales = 0;
    for (var item in sales) {
      totalSales += _parseAmount(item['tranamt']);
    }

    return Scaffold(
      appBar: StandardAppBar(
        title: "Sales Detail Report",
        fileName: getCallerFileName().replaceAll('.dart', ''),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final isMobile = screenWidth < 600;

          // 🧩 Core scroll + zoom wrapper
          Widget reportContent = _buildReportContent(isMobile, totalSales);

          return Container(
            color: Colors.grey[100],
            padding: const EdgeInsets.all(8),
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: isMobile ? screenWidth * 1.2 : screenWidth,
                  ),
                  child: isMobile
                      ? InteractiveViewer(
                          minScale: 0.5,
                          maxScale: 3.0,
                          boundaryMargin: const EdgeInsets.all(20),
                          child: Transform.scale(
                            scale: 0.8,
                            alignment: Alignment.topLeft,
                            child: reportContent,
                          ),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: reportContent,
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // =========================
  // 🧩 Report Content Builder
  // =========================
  Widget _buildReportContent(bool isMobile, double totalSales) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ======= Title =======
          Center(
            child: Text(
              "Other Sales Detail",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ======= Loop over sales =======
          ...sales.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;

            final code = item['trancode'] ?? '';
            final soldCode = item['transoldcode'] ?? '';
            final soldName = item['transoldname'] ?? '';
            final date = item['trandate'] ?? '';
            final amount = _parseAmount(item['tranamt']);

            const sep = 253;
            List<String> itemList = item['itemraw']?.toString().split(String.fromCharCode(sep)) ?? [];
            List<String> descList = item['descraw']?.toString().split(String.fromCharCode(sep)) ?? [];
            List<String> qtyList = item['qtyraw']?.toString().split(String.fromCharCode(sep)) ?? [];
            List<String> uprsList = item['uprsraw']?.toString().split(String.fromCharCode(sep)) ?? [];
            List<String> amtList = item['amtraw']?.toString().split(String.fromCharCode(sep)) ?? [];

            // Auto numbering only for valid amounts
            List<String> itemNew = [];
            int count = 0;
            for (int i = 0; i < amtList.length; i++) {
              final amtStr = amtList[i].replaceAll(',', '').trim();
              final amt = double.tryParse(amtStr);
              if (amt != null && amt > 0) {
                count++;
                itemNew.add(count.toString());
              } else {
                itemNew.add(' ');
              }
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== Record Info =====
                Container(
                  decoration: BoxDecoration(
                    color: index.isEven ? Colors.white : Colors.grey[100],
                    border: const Border(bottom: BorderSide(color: Colors.grey)),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow("Tran Code:", code, isMobile),
                      _buildInfoRow("Tran Date:", date, isMobile),
                      _buildInfoRow("Sold Code:", soldCode, isMobile),
                      _buildInfoRow("Sold Name:", soldName, isMobile),
                    ],
                  ),
                ),

                // ===== Header Line =====
                Container(
                  color: Colors.grey[300],
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: const Row(
                    children: [
                      SizedBox(width: 100, child: Text("Item", style: TextStyle(fontWeight: FontWeight.bold))),
                      SizedBox(width: 480, child: Text("Description", style: TextStyle(fontWeight: FontWeight.bold))),
                      SizedBox(width: 150, child: Text("Quantity", style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                      SizedBox(width: 150, child: Text("Unit Price", style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                      SizedBox(width: 150, child: Text("Amount", style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                    ],
                  ),
                ),

                // ===== Table Rows =====
                ...List.generate(itemList.length, (i) {
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    decoration: BoxDecoration(
                      color: i.isEven ? Colors.white : Colors.grey[50],
                      border: const Border(bottom: BorderSide(color: Colors.grey, width: 0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 100, child: Text(itemNew[i])),
                        SizedBox(width: 480, child: Text(descList.length > i ? descList[i] : '')),
                        SizedBox(
                          width: 150,
                          child: Text(qtyList.length > i ? qtyList[i] : '', textAlign: TextAlign.center),
                        ),
                        SizedBox(
                          width: 150,
                          child: Text(uprsList.length > i ? uprsList[i] : '', textAlign: TextAlign.right),
                        ),
                        SizedBox(
                          width: 150,
                          child: Text(
                            amtList.length > i
                                ? (amtList[i].trim().isEmpty || double.tryParse(amtList[i].replaceAll(',', '').trim()) == null
                                    ? ' '
                                    : NumberFormat('#,##0.00').format(double.parse(amtList[i].replaceAll(',', '').trim())))
                                : '',
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 12),
              ],
            );
          }),

          const Divider(thickness: 2, height: 24),

          // ======= Total Summary =======
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            color: Colors.blue[50],
            child: Row(
    mainAxisAlignment: MainAxisAlignment.end, // ✅ push to right side
    children: [
      const SizedBox(
        width: 150,
        child: Text(
          "Total",
          style: TextStyle(fontWeight: FontWeight.bold),
          textAlign: TextAlign.right,
        ),
      ),
      const SizedBox(width: 16),
      SizedBox(
        width: 150,
        child: Text(
          NumberFormat('#,##0.00').format(totalSales),
          style: const TextStyle(fontWeight: FontWeight.bold),
          textAlign: TextAlign.right,
        ),
      ),
    ],

            ),
          ),
        ],
      ),
    );
  }

  // 🧩 Helper for info rows
  Widget _buildInfoRow(String label, String value, bool isMobile) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SizedBox(
        width: isMobile ? 600 : 800,
        child: Row(
          children: [
            SizedBox(width: 150, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
            Expanded(child: Text(value)),
          ],
        ),
      ),
    );
  }
}
