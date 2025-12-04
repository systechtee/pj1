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

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return MediaQuery(
      // 👇 Adjust font size globally for mobile
      data: MediaQuery.of(context).copyWith(
        textScaleFactor: isMobile ? 0.85 : 1.0,
      ),
      child: Scaffold(
        appBar: StandardAppBar(
          title: "Sales Detail Report",
          fileName: getCallerFileName().replaceAll('.dart', ''),
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final isMobile = screenWidth < 600;

            // ✅ Core report body
            Widget reportContent = _buildReportContent(context, isMobile, totalSales);

            // ✅ On mobile, shrink + allow zoom; on desktop, natural size
            return Container(
              color: Colors.grey[100],
              padding: const EdgeInsets.all(8),
              child: Align(
                alignment: Alignment.topCenter,
                child: isMobile
                    ? InteractiveViewer(
                        minScale: 0.8,
                        maxScale: 2.5,
                        boundaryMargin: const EdgeInsets.all(20),
                        child: SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minWidth: screenWidth),
                            child: reportContent,
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minWidth: screenWidth),
                          child: reportContent,
                        ),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }

  // =========================
  // 🧩 Report Content Builder
  // =========================
  Widget _buildReportContent(BuildContext context, bool isMobile, double totalSales) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scale = MediaQuery.of(context).textScaleFactor;

    // ✅ Define column widths responsively
    double col(String key) {
      if (!isMobile) {
        switch (key) {
          case 'item':
            return 100;
          case 'desc':
            return 480;
          case 'qty':
          case 'uprs':
          case 'amt':
            return 150;
          default:
            return 100;
        }
      } else {
        // ✅ Mobile: shrink proportionally to screen width
        return screenWidth / 5; // roughly 5 columns
      }
    }

    // ✅ Base text sizes (scale applied automatically)
    final double headerSize = 16 * scale;
    final double textSize = 14 * scale;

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
              style: TextStyle(
                fontSize: isMobile ? 18 * scale : 22,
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

            // Auto numbering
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
                      _buildInfoRow("Tran Code:", code, isMobile, textSize),
                      _buildInfoRow("Tran Date:", date, isMobile, textSize),
                      _buildInfoRow("Sold Code:", soldCode, isMobile, textSize),
                      _buildInfoRow("Sold Name:", soldName, isMobile, textSize),
                    ],
                  ),
                ),

                // ===== Header Line =====
                Container(
                  color: Colors.grey[300],
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Row(
                    children: [
                      SizedBox(width: col('item'), child: Text("Item", style: TextStyle(fontWeight: FontWeight.bold, fontSize: headerSize))),
                      SizedBox(width: col('desc'), child: Text("Description", style: TextStyle(fontWeight: FontWeight.bold, fontSize: headerSize))),
                      SizedBox(
                        width: col('qty'),
                        child: Text("Qty", style: TextStyle(fontWeight: FontWeight.bold, fontSize: headerSize), textAlign: TextAlign.center),
                      ),
                      SizedBox(
                        width: col('uprs'),
                        child: Text("Unit Price", style: TextStyle(fontWeight: FontWeight.bold, fontSize: headerSize), textAlign: TextAlign.right),
                      ),
                      SizedBox(
                        width: col('amt'),
                        child: Text("Amount", style: TextStyle(fontWeight: FontWeight.bold, fontSize: headerSize), textAlign: TextAlign.right),
                      ),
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
                        SizedBox(width: col('item'), child: Text(itemNew[i], style: TextStyle(fontSize: textSize))),
                        SizedBox(width: col('desc'), child: Text(descList.length > i ? descList[i] : '', style: TextStyle(fontSize: textSize))),
                        SizedBox(
                          width: col('qty'),
                          child: Text(qtyList.length > i ? qtyList[i] : '', textAlign: TextAlign.center, style: TextStyle(fontSize: textSize)),
                        ),
                        SizedBox(
                          width: col('uprs'),
                          child: Text(uprsList.length > i ? uprsList[i] : '', textAlign: TextAlign.right, style: TextStyle(fontSize: textSize)),
                        ),
                        SizedBox(
                          width: col('amt'),
                          child: Text(
                            amtList.length > i
                                ? (amtList[i].trim().isEmpty || double.tryParse(amtList[i].replaceAll(',', '').trim()) == null
                                    ? ' '
                                    : NumberFormat('#,##0.00').format(double.parse(amtList[i].replaceAll(',', '').trim())))
                                : '',
                            textAlign: TextAlign.right,
                            style: TextStyle(fontSize: textSize),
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
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  width: isMobile ? screenWidth / 3 : 150,
                  child: Text(
                    "Total",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: headerSize),
                    textAlign: TextAlign.right,
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: isMobile ? screenWidth / 4 : 150,
                  child: Text(
                    NumberFormat('#,##0.00').format(totalSales),
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: headerSize),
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
  Widget _buildInfoRow(String label, String value, bool isMobile, double textSize) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: isMobile ? 100 : 150,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: Text(value, style: TextStyle(fontSize: textSize)),
          ),
        ],
      ),
    );
  }
}
