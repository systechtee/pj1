import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart'; // ✅ add this
import '../utils/printer_helper.dart';
import '../utils/pdf_helper.dart';
import '../widgets/report_action_buttons.dart'; // 👈 import this
import '../utils/email_helper.dart'; // must exist send email_helper
import '../config_manager.dart';
import 'dart:convert';           // For jsonEncode
import 'dart:io';                // For File (desktop/mobile)
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:path_provider/path_provider.dart'; // For getTemporaryDirectory
import 'package:http/http.dart' as http; // For http.post
import 'package:open_filex/open_filex.dart'; // For opening file on device
import '../utils/web_download_helper_stub.dart'
    if (dart.library.html) '../utils/web_download_helper_web.dart';
import '../global_data.dart';
import '../widgets/standard_appbar.dart';
import '../utils/display_program_name.dart';  // adjust path according to your folder structure

final ddmmyyyy = DateFormat('dd-MM-yyyy'); // Example: 08 Nov




class hprcp_2_monthly_sales_report_screen extends StatelessWidget {

  final String monthKey;
  final List<dynamic> sales;

  const hprcp_2_monthly_sales_report_screen({
    Key? key,
    required this.monthKey,
    required this.sales,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final displayMonth =
        DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));

    double totalSales = 0;
    int totalInvoices = sales.length;

    for (var item in sales) {
      final amtStr = item['totalpaid']?.toString().replaceAll(',', '').trim() ?? '0';
      totalSales += double.tryParse(amtStr) ?? 0;
    }

    return Scaffold(

      appBar: StandardAppBar(title: "Monthly Receipts Report - $displayMonth", 
                            fileName: getCallerFileName().replaceAll('.dart', ''),),
     body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          return SingleChildScrollView(
           scrollDirection: Axis.horizontal, // allow left-right scrolling
            child: SingleChildScrollView(
             scrollDirection: Axis.vertical, // UP–DOWN
             child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: isMobile ? constraints.maxWidth * 1.2 : constraints.maxWidth,),


        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "Loan Receipts - Monthly Receipts Summary Report",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            Center(child: Text("Month: $displayMonth")),
                    const SizedBox(height: 16),
          
          // ✅ Reusable Button Row
            ReportActionButtons(
              onGeneratePrinter: _generatePrinter,
              onGenerateEmail: () => _generateEmail(context),  // ✅ wrap in lambda
              onGeneratePdf: () => _generatePdf(context),
              onGenerateExcel: () => _generateExcel(context),
            ),

            const SizedBox(height: 16),



            // Table Header
            Container(
              color: Colors.grey[300],
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: const [
                  SizedBox(width:100, child: Text("Receipt No", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("Receipt Date", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:400, child: Text("Name", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("Vehicle No", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("Payment Type", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("Amount",style: TextStyle(fontWeight: FontWeight.normal),textAlign: TextAlign.right,)),
                  SizedBox(width:60),
                  SizedBox(width:400, child: Text("Receipt Detail", style: TextStyle(fontWeight: FontWeight.bold))),

                ],
              ),
            ),

            // Table Rows
            ...sales.map((item) {
              final code = item['trancode'] ?? '';
              final date = item['trandate'] ?? '';
              final soldName = item['name'] ?? '';
              final vehicleno = item['vehicleno'] ?? '';
              final paymenttype = item['paymenttype'] ?? '';

              final amtStr = item['totalpaid']?.toString().replaceAll(',', '').trim() ?? '0';
              final amount = double.tryParse(amtStr) ?? 0;
              final receiptdesc = item['receiptdesc'] ?? '';

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey)),
                ),
                child: Row(
                  children: [
                    SizedBox(width:100, child: Text(code)),
                    SizedBox(width:100, child: Text(date)),
                    SizedBox(width:400, child: Text(soldName)),
                    SizedBox(width:100, child: Text(vehicleno)),
                    SizedBox(width:100, child: Text(paymenttype)),
                    SizedBox(width:100, child: Text(NumberFormat('#,##0.00').format(amount),style: TextStyle(fontWeight: FontWeight.normal),textAlign: TextAlign.right,)),
                    SizedBox(width:60),
                    SizedBox(width:400, child: Text(receiptdesc)),
                   // SizedBox(width: 100,child: Text('Month',style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.left,)),
                  ],
                ),
              );
            }).toList(),

            const Divider(thickness: 2, height: 24),

            // Total
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              color: Colors.blue[50],
              child: Row(
                children: [
                  SizedBox(width:100, child: Text("Total", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: SizedBox()), // empty columns
                  SizedBox(width:400, child: Text("Receipts: $totalInvoices", style: const TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100),
                  SizedBox(width:100),
                  SizedBox(width:100, child: Text(NumberFormat('#,##0.00').format(totalSales), style: const TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),
            const Divider(thickness: 2, height: 24),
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
  final headers = ["Receipt No", "Receipt Date", "Name", "Vehicle No", "Payment Type", "Amount (RM)", "Receipt Detail"];
  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['totalpaid']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
   final rows = sales.map<List<dynamic>>((item) {
   final code = item['trancode']?.toString() ?? '';
   final date = item['trandate']?.toString() ?? '';
   final name = item['name']?.toString() ?? '';
   final vehicleno = item['vehicleno']?.toString() ?? '';
   final paymenttype = item['paymenttype']?.toString() ?? '';
   final amt = double.tryParse(item['totalpaid']?.toString().replaceAll(',', '').trim() ?? '0',) ?? 0.0;
   final receiptdesc = item['receiptdesc']?.toString() ?? '';

      return [code, date, name, vehicleno, paymenttype, amt, receiptdesc];
    }).toList();
  final defaultFontSize = 8.0; // Or compute scaling based on table width
  PrinterHelper.printReport(
    reportTitle1: 'Loan Receipts - Monthly Receipts For - $displayMonth',
    reportTitle2: "",
    reportTitle3: '',
    reportSTitle: reportSTitle,


    headers: headers,
    rows: rows,
    showTotals: true,
    totalColumnIndexes: [5],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topRight,
      pw.Alignment.topLeft

    ],
    columnFormats: [
      'string','string','string','string','string','decimal','string'
    ],
    columnWidths: [40,40,150,40,40,40,150],
    pageFormat: PdfPageFormat.a4.landscape,
    defaultFontSize: defaultFontSize, // 👈 pass here
  );
}


 // pdf
 void _generatePdf(BuildContext context) async {
  final headers = ["Receipt No", "Receipt Date", "Name", "Vehicle No", "Payment Type", "Amount (RM)", "Receipt Detail"];
  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['totalpaid']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
   final rows = sales.map<List<dynamic>>((item) {
   final code = item['trancode']?.toString() ?? '';
   final date = item['trandate']?.toString() ?? '';
   final name = item['name']?.toString() ?? '';
   final vehicleno = item['vehicleno']?.toString() ?? '';
   final paymenttype = item['paymenttype']?.toString() ?? '';
   final amt = double.tryParse(item['totalpaid']?.toString().replaceAll(',', '').trim() ?? '0',) ?? 0.0;
   final receiptdesc = item['receiptdesc']?.toString() ?? '';

      return [code, date, name, vehicleno, paymenttype, amt, receiptdesc];
    }).toList();
 
  final defaultFontSize = 8.0; // Or compute scaling based on table width
  final filePath = await PdfHelper.generateReportPdf(
  fileName: 'Loan_Receipts_Monthly_Summary_Report_$displayMonth',
    reportTitle1: 'Loan Receipts - Monthly Receipts For - $displayMonth',
    reportTitle2: "",
    reportTitle3: '',
    reportSTitle: reportSTitle,


    headers: headers,
    rows: rows,
    showTotals: true,
    totalColumnIndexes: [5],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topRight,
      pw.Alignment.topLeft

    ],
    columnFormats: [
      'string','string','string','string','string','decimal','string'
    ],
    columnWidths: [40,40,150,40,40,40,150],
    pageFormat: PdfPageFormat.a4.landscape,
    defaultFontSize: defaultFontSize, // 👈 pass here
 );

  // Optional: show success message
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('PDF saved: $filePath')),
  );
 }

// generate email
void _generateEmail(BuildContext context) async {
  final headers = ["Receipt No", "Receipt Date", "Name", "Vehicle No", "Payment Type", "Amount (RM)", "Receipt Detail"];
  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['totalpaid']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
   final rows = sales.map<List<dynamic>>((item) {
   final code = item['trancode']?.toString() ?? '';
   final date = item['trandate']?.toString() ?? '';
   final name = item['name']?.toString() ?? '';
   final vehicleno = item['vehicleno']?.toString() ?? '';
   final paymenttype = item['paymenttype']?.toString() ?? '';
   final amt = double.tryParse(item['totalpaid']?.toString().replaceAll(',', '').trim() ?? '0',) ?? 0.0;
   final receiptdesc = item['receiptdesc']?.toString() ?? '';

      return [code, date, name, vehicleno, paymenttype, amt, receiptdesc];
    }).toList();

  final defaultFontSize = 8.0;

  EmailHelper.showEmailDialog(
    context,
    reportTitle: 'Loan Receipts - Monthly Receipts For - $displayMonth',
    sales: sales,
    pdfGenerator: () async {
      // ✅ Use generateReportPdfBytes instead of generateReportPdf
      final pdfBytes = await PdfHelper.generateReportPdfBytes(
    reportTitle1: 'Loan Receipts - Monthly Receipts For - $displayMonth',
    reportTitle2: "",
    reportTitle3: '',
    reportSTitle: reportSTitle,


    headers: headers,
    rows: rows,
    showTotals: true,
    totalColumnIndexes: [5],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topRight,
      pw.Alignment.topLeft

    ],
    columnFormats: [
      'string','string','string','string','string','decimal','string'
    ],
    columnWidths: [40,40,150,40,40,40,150],
    pageFormat: PdfPageFormat.a4.landscape,
    defaultFontSize: defaultFontSize, // 👈 pass here
      );

      return pdfBytes; // ✅ Return Uint8List
    },
  );
}


Future<void> _generateExcel(BuildContext context) async {
  final url = Uri.parse('${ConfigManager.defaultBaseUrl}/api/Excel/GenerateExcel');
  final headers = ["Receipt No", "Receipt Date", "Name", "Vehicle No", "Payment Type", "Amount (RM)", "Receipt Detail"];
  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['totalpaid']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
   final rows = sales.map<List<dynamic>>((item) {
   final code = item['trancode']?.toString() ?? '';
   final date = item['trandate']?.toString() ?? '';
   final name = item['name']?.toString() ?? '';
   final vehicleno = item['vehicleno']?.toString() ?? '';
   final paymenttype = item['paymenttype']?.toString() ?? '';
   final amt = double.tryParse(item['totalpaid']?.toString().replaceAll(',', '').trim() ?? '0',) ?? 0.0;
   final receiptdesc = item['receiptdesc']?.toString() ?? '';

      return [code, date, name, vehicleno, paymenttype, amt, receiptdesc];
    }).toList();


  // Prepare totals row (like PDF)
  final summaryRow = ['Monthly Total','','',total];


final logoBase64 = GlobalData.branchlogoBytes != null
    ? base64Encode(GlobalData.branchlogoBytes!)
    : null;

 final body = jsonEncode({
  "title": 'Loan Receipts - Monthly Receipts For - $displayMonth',
  "title2": "",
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
      final fileName = 'Other_Sales_Monthly_Summary_Report_$displayMonth.xlsx';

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

