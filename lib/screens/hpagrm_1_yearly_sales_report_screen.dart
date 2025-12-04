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

class hpagrm_1_yearly_sales_report_screen extends StatelessWidget {
  final Map<String, double> monthlyTotals;
  final Map<String, int> monthlyInvoices;
  final int totalInvoices;
  final double totalSales;
  final int year;
  final DateTime? datefrom;
  final DateTime? dateto;
  final Map<String, Map<String, Map<String, dynamic>>> paymenttype;
  final Map<String, Map<String, Map<String, dynamic>>> yearlypaymenttype;

  const hpagrm_1_yearly_sales_report_screen({
    Key? key,
    required this.monthlyTotals,
    required this.monthlyInvoices,
    required this.totalInvoices,
    required this.totalSales,
    required this.year,
    required this.datefrom,
    required this.dateto,
    required this.paymenttype,
    required this.yearlypaymenttype,

  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat('#,##0.00');

    return Scaffold(
      appBar: StandardAppBar(
        title: "Loan Agreements - Yearly Loan Summary Report",
        fileName: getCallerFileName().replaceAll('.dart', ''),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth:
                      isMobile ? constraints.maxWidth * 1.2 : constraints.maxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        "Loan Agreements - Yearly Loan Summary Report",
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        "Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",
                      ),
                    ),
                    const SizedBox(height: 16),
                    ReportActionButtons(
                      onGeneratePrinter: _generatePrinter,
                      onGenerateEmail: () => _generateEmail(context),
                      onGeneratePdf: () => _generatePdf(context),
                      onGenerateExcel: () => _generateExcel(context),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      color: Colors.grey[300],
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 4),
                      child: const Row(
                        children: [
                          SizedBox(
                              width: 100,
                              child: Text(
                                'Month',
                                style: TextStyle(fontWeight: FontWeight.bold),
                                textAlign: TextAlign.left,
                              )),
                          SizedBox(
                              width: 100,
                              child: Text(
                                'Loan',
                                style: TextStyle(fontWeight: FontWeight.bold),
                                textAlign: TextAlign.right,
                              )),
                          SizedBox(
                              width: 100,
                              child: Text(
                                'total Loan',
                                style: TextStyle(fontWeight: FontWeight.bold),
                                textAlign: TextAlign.right,
                              )),
                          SizedBox(width: 40),
                          SizedBox(
                              width: 300,
                              child: Text(
                                'Loan Description Summary',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold),
                                textAlign: TextAlign.left,
                              )),
                        ],
                      ),
                    ),

                    // Dynamic rows with payment types
                    ...monthlyTotals.keys.map((monthKey) {
                      final total = monthlyTotals[monthKey] ?? 0;
                      final invoices = monthlyInvoices[monthKey] ?? 0;
                      final displayMonth = DateFormat('MMM yyyy')
                          .format(DateFormat('yyyy-MM').parse(monthKey));

                      final paymentEntries =
                          paymenttype[monthKey]?.entries.toList() ?? [];

                      List<Widget> rows = [];
                      for (int i = 0; i < paymentEntries.length; i++) {
 			 final amount = paymentEntries[i].value["amount"] ?? 0.0;
 			 final units  = paymentEntries[i].value["units"] ?? 0;
                        final paymentDesc =
                            "${paymentEntries[i].key}: [${units}] loan (${numberFormat.format(amount)})";

                        rows.add(
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 4, horizontal: 4),
                            decoration: const BoxDecoration(
                              border: Border(
                                  bottom: BorderSide(color: Colors.grey)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Show month, invoices, total only on first payment row
                                if (i == 0) ...[
                                  SizedBox(
                                      width: 100,
                                      child: Text(displayMonth,
                                          textAlign: TextAlign.left)),
                                  SizedBox(
                                      width: 100,
                                      child: Text('$invoices',
                                          textAlign: TextAlign.right)),
                                  SizedBox(
                                      width: 100,
                                      child: Text(
                                          numberFormat.format(total),
                                          textAlign: TextAlign.right)),
                                ] else ...[
                                  SizedBox(width: 100),
                                  SizedBox(width: 100),
                                  SizedBox(width: 100),
                                ],
                                const SizedBox(width: 40),
                                SizedBox(
                                  width: 300,
                                  child: Text(
                                    paymentDesc,
                                    style:
                                        const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return rows;
                    }).expand((element) => element).toList(),

                    const Divider(thickness: 2, height: 24),

                    // Yearly total row
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 4),
                      color: Colors.blue[50],
                      child: Row(
                        children: [
                          SizedBox(
                              width: 140,
                              child: Text('Yearly Total',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.left)),
                          SizedBox(
                              width: 100,
                              child: Text('$totalInvoices',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.right)),
                          SizedBox(
                              width: 100,
                              child: Text(numberFormat.format(totalSales),
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.right)),
                          const SizedBox(width: 40),
                        ],
                      ),
                    ),
    // Add your breakdown rows AFTER the container
   ...((yearlypaymenttype[year.toString()]?.entries.toList()) ?? [])
        .map((e) {
      final name = e.key;
      final units = e.value["units"] ?? 0;
      final amount = e.value["amount"] ?? 0.0;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Row(
          children: [
            SizedBox(width: 140, child: Text(name)),
            SizedBox(
              width: 100,
              child: Text('$units', textAlign: TextAlign.right),
            ),
            SizedBox(
              width: 100,
              child: Text(numberFormat.format(amount),
                  textAlign: TextAlign.right
             ),
            ),
          ],
        ),
      );
    }).toList(),
  ],
),



                    const Divider(thickness: 2, height: 40),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }


  // report
void _generatePrinter() {
  final headers = [
    'Month', 'Loan', 'Total Loan', 'Loan Description Summary '
  ];
  final List<String> reportSTitle = [];
  final rows = <List<dynamic>>[];

  monthlyTotals.keys.forEach((monthKey) {
   final total = monthlyTotals[monthKey] ?? 0;
   final invoices = monthlyInvoices[monthKey] ?? 0;
   final displayMonth =
      DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
   final paymentEntries = paymenttype[monthKey]?.entries.toList() ?? [];

   if (paymentEntries.isEmpty) {
    // No payments → Just add normal row
    rows.add([displayMonth, invoices, total, ""]);
   } else {
    for (int i = 0; i < paymentEntries.length; i++) {
      final amount = paymentEntries[i].value["amount"] ?? 0.0;
      final units  = paymentEntries[i].value["units"] ?? 0;
      String payDesc =
          "${paymentEntries[i].key}: [${units}] loan (${NumberFormat('#,##0.00').format(amount)})";

      if (i == 0) {
        // First payment type shares the same row with month/invoices/total
        rows.add([displayMonth, invoices, total, payDesc]);
      } else {
        // Additional payment types go into next rows
        rows.add(["", "", "", payDesc]);
      }
     }
   }
 });
  final defaultFontSize = 8.0; // Or compute scaling based on table width
  PrinterHelper.printReport(
    reportTitle1: 'Loan Agreements - Yearly Loan Summary Report',
    reportTitle2: "Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",
    reportTitle3: '',
    reportSTitle: reportSTitle,
    headers: headers,
    rows: rows,
    showTotals: true,
    totalColumnIndexes: [1,2],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.center,
      pw.Alignment.topRight,
      pw.Alignment.topLeft,
    ],
    columnFormats: [
      'string','int','decimal','string',
    ],
    columnWidths: [50,50,50,150],
    pageFormat: PdfPageFormat.a4,
    defaultFontSize: defaultFontSize, // 👈 pass here
  );
}


 // pdf
 void _generatePdf(BuildContext context) async {
  final headers = [
    'Month', 'Loan', 'Total Loan', 'Loan Description Summary '
  ];
  final List<String> reportSTitle = [];
  final rows = <List<dynamic>>[];

  monthlyTotals.keys.forEach((monthKey) {
   final total = monthlyTotals[monthKey] ?? 0;
   final invoices = monthlyInvoices[monthKey] ?? 0;
   final displayMonth =
      DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
   final paymentEntries = paymenttype[monthKey]?.entries.toList() ?? [];

   if (paymentEntries.isEmpty) {
    // No payments → Just add normal row
    rows.add([displayMonth, invoices, total, ""]);
   } else {
    for (int i = 0; i < paymentEntries.length; i++) {
      final amount = paymentEntries[i].value["amount"] ?? 0.0;
      final units  = paymentEntries[i].value["units"] ?? 0;
      String payDesc =
          "${paymentEntries[i].key}: [${units}] loan (${NumberFormat('#,##0.00').format(amount)})";

      if (i == 0) {
        // First payment type shares the same row with month/invoices/total
        rows.add([displayMonth, invoices, total, payDesc]);
      } else {
        // Additional payment types go into next rows
        rows.add(["", "", "", payDesc]);
      }
     }
   }
 });
  final defaultFontSize = 8.0; // Or compute scaling based on table width
  final filePath = await PdfHelper.generateReportPdf(
  fileName: 'Loan_Agreement_Yearly_Summary_Report_$year',
    reportTitle1: 'Loan Agreements - Yearly Loan Summary Report',
    reportTitle2: "Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",
    reportTitle3: '',
    reportSTitle: reportSTitle,
    headers: headers,
    rows: rows,
    showTotals: true,
    totalColumnIndexes: [1,2],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.center,
      pw.Alignment.topRight,
      pw.Alignment.topLeft,
    ],
    columnFormats: [
      'string','int','decimal','string',
    ],
    columnWidths: [50,50,50,150],
    pageFormat: PdfPageFormat.a4,
    defaultFontSize: defaultFontSize, // 👈 pass here
 );

  // Optional: show success message
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('PDF saved: $filePath')),
  );
 }


// generate email
void _generateEmail(BuildContext context) async {
  final headers = [
    'Month', 'Loan', 'Total Loan', 'Loan Description Summary '
  ];
  final List<String> reportSTitle = [];
  final rows = <List<dynamic>>[];

  monthlyTotals.keys.forEach((monthKey) {
   final total = monthlyTotals[monthKey] ?? 0;
   final invoices = monthlyInvoices[monthKey] ?? 0;
   final displayMonth =
      DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
   final paymentEntries = paymenttype[monthKey]?.entries.toList() ?? [];

   if (paymentEntries.isEmpty) {
    // No payments → Just add normal row
    rows.add([displayMonth, invoices, total, ""]);
   } else {
    for (int i = 0; i < paymentEntries.length; i++) {
      final amount = paymentEntries[i].value["amount"] ?? 0.0;
      final units  = paymentEntries[i].value["units"] ?? 0;
      String payDesc =
          "${paymentEntries[i].key}: [${units}] loan (${NumberFormat('#,##0.00').format(amount)})";

      if (i == 0) {
        // First payment type shares the same row with month/invoices/total
        rows.add([displayMonth, invoices, total, payDesc]);
      } else {
        // Additional payment types go into next rows
        rows.add(["", "", "", payDesc]);
      }
     }
   }
 });
  final defaultFontSize = 8.0; // Or compute scaling based on table width

  EmailHelper.showEmailDialog(
    context,
    reportTitle: 'Loan Agreements - Yearly Loan Summary Report ($year)',
    sales: monthlyTotals.keys.toList(),
    pdfGenerator: () async {
      // ✅ Use generateReportPdfBytes instead of generateReportPdf
      final pdfBytes = await PdfHelper.generateReportPdfBytes(
    reportTitle1: 'Loan Agreements - Yearly Loan Summary Report',
    reportTitle2: "Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",
    reportTitle3: '',
    reportSTitle: reportSTitle,
    headers: headers,
    rows: rows,
    showTotals: true,
    totalColumnIndexes: [1,2],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.center,
      pw.Alignment.topRight,
      pw.Alignment.topLeft,
    ],
    columnFormats: [
      'string','int','decimal','string',
    ],
    columnWidths: [50,50,50,150],
    pageFormat: PdfPageFormat.a4,
        defaultFontSize: defaultFontSize,
      );

      return pdfBytes; // ✅ Return Uint8List
    },
  );
}


Future<void> _generateExcel(BuildContext context) async {
  final url = Uri.parse('${ConfigManager.defaultBaseUrl}/api/Excel/GenerateExcel');

  final headers = [
    'Month', 'Loan', 'Total Loan', 'Loan Description Summary '
  ];
  final List<String> reportSTitle = [];
  final rows = <List<dynamic>>[];

  monthlyTotals.keys.forEach((monthKey) {
   final total = monthlyTotals[monthKey] ?? 0;
   final invoices = monthlyInvoices[monthKey] ?? 0;
   final displayMonth =
      DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
   final paymentEntries = paymenttype[monthKey]?.entries.toList() ?? [];

   if (paymentEntries.isEmpty) {
    // No payments → Just add normal row
    rows.add([displayMonth, invoices, total, ""]);
   } else {
    for (int i = 0; i < paymentEntries.length; i++) {
      final amount = paymentEntries[i].value["amount"] ?? 0.0;
      final units  = paymentEntries[i].value["units"] ?? 0;
      String payDesc =
          "${paymentEntries[i].key}: [${units}] loan (${NumberFormat('#,##0.00').format(amount)})";

      if (i == 0) {
        // First payment type shares the same row with month/invoices/total
        rows.add([displayMonth, invoices, total, payDesc]);
      } else {
        // Additional payment types go into next rows
        rows.add(["", "", "", payDesc]);
      }
     }
   }
 });

  // Prepare totals row (like PDF)
    final numberFormat = NumberFormat('#,##0.00');

  final summaryRow = [
    'Yearly Total',
    totalInvoices,
    numberFormat.format(totalSales),
  ];


final logoBase64 = GlobalData.branchlogoBytes != null
    ? base64Encode(GlobalData.branchlogoBytes!)
    : null;

 final body = jsonEncode({
  "title": "Loan Agreements - Yearly Loan Summary Report ",
  "title2": "Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",
  "title3": "", // 👈 add title3
  "companyName": "",      // 👈 add real value
  "branchName": GlobalData.branchName,      // 👈 add real value
  "branchAddress": GlobalData.branchAddress,    // 👈 add real value
  "branchTelFax": GlobalData.branchTelfax, // 👈 add real value
  "branchSstNo": GlobalData.branchSstno ,      // 👈 add real value
  "logoBase64": logoBase64,                 // 👈 optional: can be empty string
  "headers": headers,
  "rows": rows,
  "summaryRow": summaryRow,
});


  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 200) {
      final bytes = response.bodyBytes;
      final fileName = 'Hpagrm_Loan_Yearly_Summary_Report_$year.xlsx';

      if (kIsWeb) {
        WebDownloadHelper.downloadExcel(bytes, fileName);
      } else {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(bytes);
        await OpenFilex.open(file.path);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to generate Excel (HTTP ${response.statusCode})')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error generating Excel: $e')),
    );
  }
}




}
