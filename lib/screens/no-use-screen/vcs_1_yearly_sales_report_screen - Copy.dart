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

class vcs_1_yearly_sales_report_screen extends StatelessWidget {
  final Map<String, double> monthlyTotals;
  final Map<String, int> monthlyInvoices;
  final int totalInvoices;
  final double totalSales;
  final int year;
  final DateTime? datefrom;
  final DateTime? dateto;
  final  Map<String, Map<String, int>> newused;
 
  const vcs_1_yearly_sales_report_screen({
    Key? key,
    required this.monthlyTotals,
    required this.monthlyInvoices,
    required this.totalInvoices,
    required this.totalSales,
    required this.year,
    required this.datefrom,
    required this.dateto,
    required this.newused,

  }) : super(key: key);

  static const double _windowsFixedWidth = 1000.0; // change if needed

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat('#,##0.00');
    return Scaffold(
      appBar: StandardAppBar(title: "Vehicle Customer Sales - Yearly Sales Summary Report", 
                            fileName: getCallerFileName().replaceAll('.dart', ''),),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "Vehicle Customer Sales - Yearly Sales Summary Report",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(child: Text("Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}")),
            const SizedBox(height: 16),

           // ✅ Reusable Button Row
            ReportActionButtons(
              onGeneratePrinter: _generatePrinter,
              onGenerateEmail: () => _generateEmail(context),  // ✅ wrap in lambda
              onGeneratePdf: () => _generatePdf(context),
              onGenerateExcel: () => _generateExcel(context),
            ),
            const SizedBox(height: 16),
            // 🧾 Display report data (table view)

            Container(
              color: Colors.grey[300],
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: const Row(
                children: [
                  Flexible(flex: 3, fit: FlexFit.loose,child: Text('Month', style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.left,)),
                  Flexible(flex: 2, fit: FlexFit.loose,child: Text('Invoices', style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,)),
                  Flexible(flex: 2, fit: FlexFit.loose,child: Text('New', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                  Flexible(flex: 2, fit: FlexFit.loose,child: Text('Used', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),        
                  Flexible(flex: 3, fit: FlexFit.loose,child: Text('Total Sales', style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,)),
                ],
              ),
            ),

            // Dynamic data rows
            ...monthlyTotals.keys.map((monthKey) {
              final total = monthlyTotals[monthKey] ?? 0;
              final invoices = monthlyInvoices[monthKey] ?? 0;
              final newCount = newused[monthKey]?["NEW"] ?? 0;
              final usedCount = newused[monthKey]?["USED"] ?? 0;
              final displayMonth = DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey)),
                ),
                child: Row(
                  children: [
                    Flexible(flex: 3, fit: FlexFit.loose,child: Text(displayMonth,textAlign: TextAlign.left,)),
                    Flexible(flex: 2, fit: FlexFit.loose,child: Text('$invoices',textAlign: TextAlign.right,)),
                    Flexible(flex: 2, fit: FlexFit.loose,child: Text('$newCount', textAlign: TextAlign.right)),
                    Flexible(flex: 2, fit: FlexFit.loose,child: Text('$usedCount', textAlign: TextAlign.right)),
                    Flexible(flex: 3, fit: FlexFit.loose,child: Text(numberFormat.format(total),textAlign: TextAlign.right,)),
                  ],
                ),
              );
            }),
            const Divider(thickness: 2, height: 24),
            // Total row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              color: Colors.blue[50],
              child: Row(
                children: [
                  const Flexible(flex: 3, fit: FlexFit.loose,child: Text('Yearly Total', style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.left,)),
                  Flexible(flex: 2, fit: FlexFit.loose,child: Text('$totalInvoices', style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,)),
 
                  Flexible(flex: 3, fit: FlexFit.loose,child: Text(numberFormat.format(totalSales), style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,)),
                ],
              ),
            ),

          const Divider(thickness: 2, height: 40),

          ],
        ),
      ),
    );
  }


// Center(child: Text(c),


  // report
void _generatePrinter() {
  final headers = [
    'Month', 'Invoices', 'Total Sales'
  ];
  final List<String> reportSTitle = [    ];

  final rows = monthlyTotals.keys.map((monthKey) {
    final total = monthlyTotals[monthKey] ?? 0;
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final displayMonth =
        DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    return [
      displayMonth, invoices, total,
    
    ];
  }).toList();
  final defaultFontSize = 12.0; // Or compute scaling based on table width
  PrinterHelper.printReport(
    reportTitle1: 'Vehicle Customer Sales - Yearly Sales Summary Report',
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
    
    ],
    columnFormats: [
      'string','int','decimal',
    ],
    columnWidths: [50,50,50],
    pageFormat: PdfPageFormat.a4,
    defaultFontSize: defaultFontSize, // 👈 pass here
  );
}


 // pdf
 void _generatePdf(BuildContext context) async {
 // final headers = ['Month', 'Invoices', 'Total Sales'];
  final headers = ['Month', 'Invoices', 'Total Sales'];
  final List<String> reportSTitle = [    ];

  final rows = monthlyTotals.keys.map((monthKey) {
    final total = monthlyTotals[monthKey] ?? 0;
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final displayMonth =
        DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    return [
    displayMonth,               // Month
    invoices.toInt(),           // Convert to integer
    total,                        // Total Sales
  
  ];

  }).toList();
  final defaultFontSize = 12.0; // Or compute scaling based on table width
  final filePath = await PdfHelper.generateReportPdf(
  fileName: 'Other_Sales_Yearly_Summary_Report_$year',
  reportTitle1: 'Vehicle Customer Sales - Yearly Sales Summary Report',
  reportTitle2: "Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",
  reportTitle3: '',
  reportSTitle: reportSTitle,
  headers: headers,
  rows: rows,
  pageFormat: PdfPageFormat.a4, // ✅ landscape PdfPageFormat.a4 if potrait
  showTotals: true,
  
  totalColumnIndexes: [1, 2], // 👈 totals for both invoices & sales
  columnAlignments: [
    pw.Alignment.topLeft,    // Month
    pw.Alignment.center,     // Invoices
    pw.Alignment.topRight,   // Total Sales
  

  ],
  columnFormats: [
    'string',  // Month
    'int',     // Invoices
    'decimal', // Total Sales
   

  ],
  columnWidths: [50, 50, 50], // 👈 Widths in PDF points (1 point ≈ 1/72 inch)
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
    'Month', 'Invoices', 'Total Sales'
  ];


  final rows = monthlyTotals.keys.map((monthKey) {
    final total = monthlyTotals[monthKey] ?? 0;
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final displayMonth =
        DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    return [
      displayMonth,               // Month
      invoices.toInt(),           // Invoices
      total,                      // Total Sales
    
    ];
  }).toList();

  final defaultFontSize = 12.0;

  EmailHelper.showEmailDialog(
    context,
    reportTitle: 'Vehicle Customer Sales - Yearly Sales Summary Report ($year)',
    sales: monthlyTotals.keys.toList(),
    pdfGenerator: () async {
      // ✅ Use generateReportPdfBytes instead of generateReportPdf
      final pdfBytes = await PdfHelper.generateReportPdfBytes(
        reportTitle1: 'Vehicle Customer Sales - Yearly Sales Summary Report',
        reportTitle2:  "Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",
        reportTitle3: '',

        headers: headers,
        rows: rows,
        pageFormat: PdfPageFormat.a4,
        showTotals: true,
        totalColumnIndexes: [1,2],
        columnAlignments: [
          pw.Alignment.topLeft,
          pw.Alignment.center,
          pw.Alignment.topRight,
      
        ],
        columnFormats: [
          'string','int','decimal',
        ],
        columnWidths: [50,50,50],
        defaultFontSize: defaultFontSize,
      );

      return pdfBytes; // ✅ Return Uint8List
    },
  );
}


Future<void> _generateExcel(BuildContext context) async {
  final url = Uri.parse('${ConfigManager.defaultBaseUrl}/api/Excel/GenerateExcel');

  // Prepare headers (same as PDF)
  final headers = [
    'Month', 'Invoices', 'Total Sales',
   
  ];

  // Prepare rows
  final rows = monthlyTotals.keys.map((monthKey) {
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final total = monthlyTotals[monthKey] ?? 0.0;
    final displayMonth =
        DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));

    return [
      displayMonth,
      invoices,
      total,
    
    ];
  }).toList();

  // Prepare totals row (like PDF)
  final summaryRow = [
    'Yearly Total',
    totalInvoices,
    totalSales,
  
  ];


final logoBase64 = GlobalData.branchlogoBytes != null
    ? base64Encode(GlobalData.branchlogoBytes!)
    : null;

 final body = jsonEncode({
  "title": "Vehicle Customer Sales - Yearly Sales Summary Report ",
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
      final fileName = 'Other_Sales_Yearly_Summary_Report_$year.xlsx';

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
