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

class vds_1_yearly_sales_report_screen extends StatelessWidget {
  final Map<String, double> monthlyTotals;
  final Map<String, int> monthlyInvoices;
  final int totalInvoices;
  final double totalSales;
  final Map<String, Map<String, int>> newused;
  final Map<String, Map<String, int>> dealer;
  final Map<String, int> tnewused;
  final Map<String, int> tdealer;
  final int year;
  final DateTime? datefrom;
  final DateTime? dateto;
  final int totalnew;
  final int totalused;
  final Map<String, Map<String, int>> model;
  final Map<String, int> tmodel;

  const vds_1_yearly_sales_report_screen({
    Key? key,
    required this.monthlyTotals,
    required this.monthlyInvoices,
    required this.totalInvoices,
    required this.totalSales,
    required this.newused,
    required this.tnewused,
    required this.dealer,
    required this.tdealer,
    required this.year,
    required this.datefrom,
    required this.dateto,
    required this.totalnew,
    required this.totalused,
    required this.model,
    required this.tmodel,

  }) : super(key: key);


  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat('#,##0.00');
    return Scaffold(
      appBar: StandardAppBar(title: "Vehicle Dealer Sales - Yearly Sales Summary Report", 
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
                    Center(child: Text("Vehicle Dealer Sales - Yearly Sales Summary Report",style: const TextStyle(fontSize: 22,fontWeight: FontWeight.bold,),),),
                    const SizedBox(height: 8),
                    Center(child: Text("Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",),),
                    const SizedBox(height: 16),
            ReportActionButtons(
              onGeneratePrinter: _generatePrinter,
              onGenerateEmail: () => _generateEmail(context),  // ✅ wrap in lambda
              onGeneratePdf: () => _generatePdf(context),
              onGenerateExcel: () => _generateExcel(context),
            ),
            const SizedBox(height: 16),
                    _buildTableHeader(),
                    // Build rows dynamically
                    ...monthlyTotals.keys.map((monthKey) {
                      return Column(
                        children: _buildMonthRows(
                          monthKey: monthKey,
                          displayMonth: DateFormat('MMM yyyy')
                              .format(DateFormat('yyyy-MM').parse(monthKey)),
                          invoices: monthlyInvoices[monthKey] ?? 0,
                          total: monthlyTotals[monthKey] ?? 0.0,
                          newUsed: newused[monthKey],
                          dealer: dealer[monthKey],
                        ),
                      );
                    }),
                    const Divider(thickness: 2, height: 24),

         
            const Divider(thickness: 2, height: 24),
            // Total row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              color: Colors.blue[50],
              child: 
               Row(
                children: [
                  SizedBox(width:100, child: Text('Yearly Total', 
                   style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.left,)),
                  SizedBox(width:100, child: Text('$totalInvoices', 
                   style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,)),
                  SizedBox(width:100, child: Text(numberFormat.format(totalSales), 
                  style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,)),
                  SizedBox(width: 100,child: Text('$totalnew',
                   style: TextStyle(fontWeight:FontWeight.bold),textAlign: TextAlign.right)),
                  SizedBox(width: 100,child: Text('$totalused',
                   style: TextStyle(fontWeight:FontWeight.bold),textAlign: TextAlign.right)),
                  const SizedBox(width: 10),
                  SizedBox(width: 500,child: Text('',
                  style: TextStyle(fontWeight:FontWeight.bold),textAlign: TextAlign.left)),
                ],
              ),
            ),
// Add dealer totals below
...tdealer.entries.map((entry) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
    color: Colors.blue[50]!.withOpacity(0.3), // optional lighter color
    child: Row(
      children: [
        SizedBox(width: 100, child: Text('')), // empty month
        SizedBox(width: 100, child: Text('', textAlign: TextAlign.right)), // empty invoices
        SizedBox(width: 100, child: Text('', textAlign: TextAlign.right)), // empty total
        SizedBox(width: 100, child: Text('', textAlign: TextAlign.right)), // empty new
        SizedBox(width: 100, child: Text('', textAlign: TextAlign.right)), // empty used
        SizedBox(
          width: 500,
          child: Text('${entry.key} - ${entry.value}',
              style: TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.left),
        ),
      ],
    ),
  );
}).toList(),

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

  // -----------------------------
  // Table header
  Widget _buildTableHeader() {
    return Container(
      color: Colors.grey[300],
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: const Row(
        children: [
          SizedBox(width: 100,child: Text('Month',
           style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.left)),
          SizedBox(width: 100,child: Text('Invoices',
           style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right)),
          SizedBox(width: 100,child: Text('Total Sales',
           style: TextStyle(fontWeight:FontWeight.bold),textAlign: TextAlign.right)),
          SizedBox(width: 100,child: Text('New',
           style: TextStyle(fontWeight:FontWeight.bold),textAlign: TextAlign.right)),
          SizedBox(width: 100,child: Text('Used',
           style: TextStyle(fontWeight:FontWeight.bold),textAlign: TextAlign.right)),
          const SizedBox(width: 10),
          SizedBox(width: 500,child: Text('Dealer',
           style: TextStyle(fontWeight:FontWeight.bold),textAlign: TextAlign.left)),
        ],
      ),
    );
  }

  // -----------------------------
  // Build grouped rows for a month
  List<Widget> _buildMonthRows({
    required String monthKey,
    required String displayMonth,
    required int invoices,
    required double total,
    Map<String, int>? newUsed,
    Map<String, int>? dealer,
  }) {
    final numberFormat = NumberFormat('#,##0.00');
    final List<Widget> rows = [];
    int counter = 0;
    if (dealer != null && dealer.isNotEmpty) {
       dealer.forEach((key, value) {
       counter++;
       if (counter ==1) {
        rows.add(Row(
        children: [
        SizedBox(width: 100, child: Text(displayMonth)),
        SizedBox(width: 100, child: Text("$invoices", textAlign: TextAlign.right)),
        SizedBox(width: 100, child: Text(numberFormat.format(total), textAlign: TextAlign.right)),
        SizedBox(width: 100,child: Text((newUsed?['NEW'] ?? 0).toString(),
style: TextStyle(fontWeight:FontWeight.normal),textAlign: TextAlign.right)),
        SizedBox(width: 100,child: Text((newUsed?['SECONDHAND'] ?? 0).toString(),
style: TextStyle  (fontWeight:FontWeight.normal),textAlign: TextAlign.right)),
        const SizedBox(width: 10),
        SizedBox(width: 500,child: Text(' $key - $value',
style: TextStyle(fontWeight:FontWeight.normal),textAlign: TextAlign.left)),
      ],
      ));
       }else {

        rows.add(Row(
          children: [

        SizedBox(width: 100, child: Text('')),
        SizedBox(width: 100, child: Text("", textAlign: TextAlign.right)),
        SizedBox(width: 100, child: Text('', textAlign: TextAlign.right)),
        SizedBox(width: 100,child: Text('',
style: TextStyle(fontWeight:FontWeight.normal),textAlign: TextAlign.right)),
        SizedBox(width: 100,child: Text('',
style: TextStyle(fontWeight:FontWeight.normal),textAlign: TextAlign.right)),
        const SizedBox(width: 10),
        SizedBox(width: 500,child: Text(' $key - $value',
style: TextStyle(fontWeight:FontWeight.normal),textAlign: TextAlign.left)),
          ],
        ));


       }


      });
    }
 
    return rows;
  }


// Center(child: Text(c),


  // report
void _generatePrinter() {
  final headers = [
    'Month', 'Invoices', 'Total Sales', 'New', 'Used', 'Dealer'
  ];
  final List<List<dynamic>> rows = [];
  monthlyTotals.keys.forEach((monthKey) {
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final total = monthlyTotals[monthKey] ?? 0.0;
    final displayMonth =
        DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    final monthNew = newused[monthKey]?['NEW'] ?? 0;
    final monthUsed = newused[monthKey]?['SECONDHAND'] ?? 0;
    final monthDealers = dealer[monthKey] ?? {};
    bool firstRow = true;
    monthDealers.forEach((dealerName, count) {
      if (firstRow) {
        rows.add([
          displayMonth,
          invoices,
          total,
          monthNew,
          monthUsed,
          "$dealerName - $count",
        ]);
        firstRow = false;
      } else {
        // Additional dealer rows → month info empty
        rows.add([
          "",    // month empty
          "",    // invoices empty
          "",    // total empty
          "",    // new empty
          "",    // used empty
          "$dealerName - $count",
        ]);
      }
    });
    if (monthDealers.isEmpty) {
      rows.add([
        displayMonth,
        invoices,
        total,
        monthNew,
        monthUsed,
        "",
      ]);
    }
  });
  final defaultFontSize = 6.0;
  PrinterHelper.printReport(
    reportTitle1: 'Vehicle Dealer Sales - Yearly Sales Summary Report',
    reportTitle2: "Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",
    reportTitle3: '',
    reportSTitle: [],
    headers: headers,
    rows: rows,
    showTotals: true,
    // Totals apply only to numeric columns
    totalColumnIndexes: [1, 2, 3, 4],
    columnAlignments: [
      pw.Alignment.topLeft,     // Month
      pw.Alignment.center,      // Invoices
      pw.Alignment.topRight,    // Total Sales
      pw.Alignment.centerRight, // New
      pw.Alignment.centerRight, // Used
      pw.Alignment.topLeft,     // Dealer
    ],
    columnFormats: [
      'string',  // Month
      'int',     // Invoices
      'decimal', // Total Sales
      'int',     // New
      'int',     // Used
      'string',  // Dealer
    ],
    columnWidths: [60, 40, 60, 40, 40, 120],
    pageFormat: PdfPageFormat.a4.landscape,
    defaultFontSize: defaultFontSize,
  );
}


 // pdf
 void _generatePdf(BuildContext context) async {
 final headers = [
    'Month', 'Invoices', 'Total Sales', 'New', 'Used', 'Dealer'
  ];
  final List<List<dynamic>> rows = [];
  monthlyTotals.keys.forEach((monthKey) {
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final total = monthlyTotals[monthKey] ?? 0.0;
    final displayMonth =
        DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    final monthNew = newused[monthKey]?['NEW'] ?? 0;
    final monthUsed = newused[monthKey]?['SECONDHAND'] ?? 0;
    final monthDealers = dealer[monthKey] ?? {};
    bool firstRow = true;
    monthDealers.forEach((dealerName, count) {
      if (firstRow) {
        rows.add([
          displayMonth,
          invoices,
          total,
          monthNew,
          monthUsed,
          "$dealerName - $count",
        ]);
        firstRow = false;
      } else {
        // Additional dealer rows → month info empty
        rows.add([
          "",    // month empty
          "",    // invoices empty
          "",    // total empty
          "",    // new empty
          "",    // used empty
          "$dealerName - $count",
        ]);
      }
    });
    if (monthDealers.isEmpty) {
      rows.add([
        displayMonth,
        invoices,
        total,
        monthNew,
        monthUsed,
        "",
      ]);
    }
  });
  final defaultFontSize = 6.0;


  final filePath = await PdfHelper.generateReportPdf(
  fileName: 'Vehicle_Dealer_Sales_Yearly_Summary_Report_$year',
    reportTitle1: 'Vehicle Dealer Sales - Yearly Sales Summary Report',
    reportTitle2: "Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",
    reportTitle3: '',
    reportSTitle: [],
    headers: headers,
    rows: rows,
    showTotals: true,
    // Totals apply only to numeric columns
    totalColumnIndexes: [1, 2, 3, 4],
    columnAlignments: [
      pw.Alignment.topLeft,     // Month
      pw.Alignment.center,      // Invoices
      pw.Alignment.topRight,    // Total Sales
      pw.Alignment.centerRight, // New
      pw.Alignment.centerRight, // Used
      pw.Alignment.topLeft,     // Dealer
    ],
    columnFormats: [
      'string',  // Month
      'int',     // Invoices
      'decimal', // Total Sales
      'int',     // New
      'int',     // Used
      'string',  // Dealer
    ],
    columnWidths: [60, 40, 60, 40, 40, 120],
    pageFormat: PdfPageFormat.a4.landscape,
    defaultFontSize: defaultFontSize,
 );

  // Optional: show success message
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('PDF saved: $filePath')),
  );
 }


// generate email
void _generateEmail(BuildContext context) async {
 final headers = [
    'Month', 'Invoices', 'Total Sales', 'New', 'Used', 'Dealer'
  ];
  final List<List<dynamic>> rows = [];
  monthlyTotals.keys.forEach((monthKey) {
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final total = monthlyTotals[monthKey] ?? 0.0;
    final displayMonth =
        DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    final monthNew = newused[monthKey]?['NEW'] ?? 0;
    final monthUsed = newused[monthKey]?['SECONDHAND'] ?? 0;
    final monthDealers = dealer[monthKey] ?? {};
    bool firstRow = true;
    monthDealers.forEach((dealerName, count) {
      if (firstRow) {
        rows.add([
          displayMonth,
          invoices,
          total,
          monthNew,
          monthUsed,
          "$dealerName - $count",
        ]);
        firstRow = false;
      } else {
        // Additional dealer rows → month info empty
        rows.add([
          "",    // month empty
          "",    // invoices empty
          "",    // total empty
          "",    // new empty
          "",    // used empty
          "$dealerName - $count",
        ]);
      }
    });
    if (monthDealers.isEmpty) {
      rows.add([
        displayMonth,
        invoices,
        total,
        monthNew,
        monthUsed,
        "",
      ]);
    }
  });
  final defaultFontSize = 6.0;

  EmailHelper.showEmailDialog(
    context,
    reportTitle: 'Vehicle Dealer Sales - Yearly Sales Summary Report ($year)',
    sales: monthlyTotals.keys.toList(),
    pdfGenerator: () async {
      // ✅ Use generateReportPdfBytes instead of generateReportPdf
      final pdfBytes = await PdfHelper.generateReportPdfBytes(
    reportTitle1: 'Vehicle Dealer Sales - Yearly Sales Summary Report',
    reportTitle2: "Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",
    reportTitle3: '',
    reportSTitle: [],
    headers: headers,
    rows: rows,
    showTotals: true,
    // Totals apply only to numeric columns
    totalColumnIndexes: [1, 2, 3, 4],
    columnAlignments: [
      pw.Alignment.topLeft,     // Month
      pw.Alignment.center,      // Invoices
      pw.Alignment.topRight,    // Total Sales
      pw.Alignment.centerRight, // New
      pw.Alignment.centerRight, // Used
      pw.Alignment.topLeft,     // Dealer
    ],
    columnFormats: [
      'string',  // Month
      'int',     // Invoices
      'decimal', // Total Sales
      'int',     // New
      'int',     // Used
      'string',  // Dealer
    ],
    columnWidths: [60, 40, 60, 40, 40, 120],
    pageFormat: PdfPageFormat.a4.landscape,
        defaultFontSize: defaultFontSize,
      );

      return pdfBytes; // ✅ Return Uint8List
    },
  );
}


Future<void> _generateExcel(BuildContext context) async {
  final url = Uri.parse('${ConfigManager.defaultBaseUrl}/api/Excel/GenerateExcel');

  final headers = [
    'Month', 'Invoices', 'Total Sales', 'New', 'Used', 'Dealer'
  ];
  final List<List<dynamic>> rows = [];
  monthlyTotals.keys.forEach((monthKey) {
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final total = monthlyTotals[monthKey] ?? 0.0;
    final displayMonth =
        DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    final monthNew = newused[monthKey]?['NEW'] ?? 0;
    final monthUsed = newused[monthKey]?['SECONDHAND'] ?? 0;
    final monthDealers = dealer[monthKey] ?? {};
    bool firstRow = true;
    monthDealers.forEach((dealerName, count) {
      if (firstRow) {
        rows.add([
          displayMonth,
          invoices,
          total,
          monthNew,
          monthUsed,
          "$dealerName - $count",
        ]);
        firstRow = false;
      } else {
        // Additional dealer rows → month info empty
        rows.add([
          "",    // month empty
          "",    // invoices empty
          "",    // total empty
          "",    // new empty
          "",    // used empty
          "$dealerName - $count",
        ]);
      }
    });
    if (monthDealers.isEmpty) {
      rows.add([
        displayMonth,
        invoices,
        total,
        monthNew,
        monthUsed,
        "",
      ]);
    }
  });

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
  "title": "Vehicle Dealer Sales - Yearly Sales Summary Report ",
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
      final fileName = 'Vehicle_Dealer_Sales_Yearly_Summary_Report_$year.xlsx';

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
