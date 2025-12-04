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
  final int totalnew;
  final int totalused;
  final int totalcash;
  final int totalownfinance;
  final int totalotherfinance;

  final double totalSales;
  final int year;
  final DateTime? datefrom;
  final DateTime? dateto;
  final  Map<String, Map<String, int>> newused;
  final  Map<String, Map<String, int>> financetype;
  final  Map<String, Map<String, int>> financeto;
  final  Map<String, Map<String, int>> brand;
  final  Map<String, Map<String, int>> tnewused;
  final  Map<String, Map<String, int>> tfinancetype;
  final  Map<String, Map<String, int>> tfinanceto;
  final  Map<String, Map<String, int>> tbrand;

  const vcs_1_yearly_sales_report_screen({
    Key? key,
    required this.monthlyTotals,
    required this.monthlyInvoices,
    required this.totalInvoices,
    required this.totalnew,
    required this.totalused,
    required this.totalcash,
    required this.totalownfinance,
    required this.totalotherfinance,

    required this.totalSales,
    required this.year,
    required this.datefrom,
    required this.dateto,
    required this.newused,
    required this.financetype,
    required this.financeto,
    required this.brand,
    required this.tnewused,
    required this.tfinancetype,
    required this.tfinanceto,
    required this.tbrand,

  }) : super(key: key);

  static const double _windowsFixedWidth = 1000.0; // change if needed

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat('#,##0.00');
    return Scaffold(
      appBar: StandardAppBar(title: "Vehicle Customer Sales - Yearly Sales Summary Report", 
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
                    Center(child: Text("Vehicle Customer Sales - Yearly Sales Summary Report",style: const TextStyle(fontSize: 22,fontWeight: FontWeight.bold,),),),
                    const SizedBox(height: 8),
                    Center(child: Text("Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",),),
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
                      child: Row(
                        children: const [
                          SizedBox(width:100,child: Text('Month',style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.left,),),
                          SizedBox(width:100,child: Text('Invoices',style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
                          SizedBox(width:100,child: Text('New',style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
                          SizedBox(width:100,child: Text('Used',style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
                          SizedBox(width:100,child: Text('CASH',style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
                          SizedBox(width:150,child: Text('OWN-FINANCE',style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
             		  SizedBox(width:150,child: Text('OTHER-FINANCE',style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
                          SizedBox(width:150,child: Text('Total Sales',style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
                        ],
                      ),
                    ),
                    // Dynamic rows
                    ...monthlyTotals.keys.map((monthKey) {
                      final total = monthlyTotals[monthKey] ?? 0.0;
                      final invoices = monthlyInvoices[monthKey] ?? 0;
                      final newCount = newused[monthKey]?['NEW'] ?? 0;
                      final usedCount = newused[monthKey]?['USED'] ?? 0;
                      final cashCount = financetype[monthKey]?['CASH'] ?? 0;
                      final ownfinCount = financetype[monthKey]?['OWN-FINANCE'] ?? 0;
                      final otherfinCount = financetype[monthKey]?['OTHER-FINANCE'] ?? 0;

                      final displayMonth = DateFormat('MMM yyyy')
                          .format(DateFormat('yyyy-MM').parse(monthKey));

                      return Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 6, horizontal: 4),
                        decoration: const BoxDecoration(
                          border:
                              Border(bottom: BorderSide(color: Colors.grey)),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                                width:100,
                                child: Text(displayMonth,
                                    textAlign: TextAlign.left)),
                            SizedBox(
                                width:100,
                                child: Text('$invoices',
                                    textAlign: TextAlign.right)),
                            SizedBox(
                                width:100,
                                child: Text('$newCount',
                                    textAlign: TextAlign.right)),
                            SizedBox(
                                width:100,
                                child: Text('$usedCount',
                                    textAlign: TextAlign.right)),
                            SizedBox(
                                width:100,
                                child: Text('$cashCount',
                                    textAlign: TextAlign.right)),
                            SizedBox(
                                width:150,
                                child: Text('$ownfinCount',
                                    textAlign: TextAlign.right)),
                            SizedBox(
                                width:150,
                                child: Text('$otherfinCount',
                                    textAlign: TextAlign.right)),
                            SizedBox(
                                width:150,
                                child: Text(numberFormat.format(total),
                                    textAlign: TextAlign.right)),
                          ],
                        ),
                      );
                    }).toList(),

                    const Divider(thickness: 2, height: 24),

                    // Total row (Yearly Total)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 4),
                      color: Colors.blue[50],
                      child: Row(
                        children: [
                          const SizedBox(
                            width:100,
                            child: Text(
                              'Yearly Total',
                              style: TextStyle(fontWeight: FontWeight.bold),
                              textAlign: TextAlign.left,
                            ),
                          ),
                          SizedBox(
                            width:100,
                            child: Text(
                              '$totalInvoices',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              textAlign: TextAlign.right,
                            ),
                          ),
                          // empty slots for New & Used totals (we can compute and show if desired)
                          SizedBox(width:100, child: Text('${tnewused["TOTAL"]?["NEW"] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
                          SizedBox(width:100, child: Text('${tnewused["TOTAL"]?["USED"] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
			  SizedBox(width:100, child: Text('${tfinancetype["TOTAL"]?["CASH"] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
			  SizedBox(width:150, child: Text('${tfinancetype["TOTAL"]?["OWN-FINANCE"] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
			  SizedBox(width:150, child: Text('${tfinancetype["TOTAL"]?["OTHER-FINANCE"] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
                          SizedBox(width:150,child: Text(numberFormat.format(totalSales),style: const TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.right,),),
                        ],
                      ),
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
    'Month', 'Invoices', 'New', 'Used', 'Cash', 'Own-Finance', 'Other-Finance', 'Total Sales'
  ];
  final List<String> reportSTitle = [    ];

  final rows = monthlyTotals.keys.map((monthKey) {
    final total = monthlyTotals[monthKey] ?? 0;
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final newCount = newused[monthKey]?['NEW'] ?? 0;
    final usedCount = newused[monthKey]?['USED'] ?? 0;
    final cashCount = financetype[monthKey]?['CASH'] ?? 0;
    final ownfinCount = financetype[monthKey]?['OWN-FINANCE'] ?? 0;
    final otherfinCount = financetype[monthKey]?['OTHER-FINANCE'] ?? 0;


    final displayMonth =
        DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    return [
      displayMonth, invoices, newCount, usedCount, cashCount, ownfinCount, otherfinCount, total,
    
    ];
  }).toList();
  final defaultFontSize = 8.0; // Or compute scaling based on table width
  PrinterHelper.printReport(
    reportTitle1: 'Vehicle Customer Sales - Yearly Sales Summary Report',
    reportTitle2: "Date From : ${ddmmyyyy.format(datefrom!)} to ${ddmmyyyy.format(dateto!)}",
    reportTitle3: '',
    reportSTitle: reportSTitle,

    headers: headers,
    rows: rows,
    showTotals: true,
    totalColumnIndexes: [1,2,3,4,5,6,7],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.center,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
    
    ],
    columnFormats: [
      'string','int','int','int','int','int','int','decimal',
    ],
    columnWidths: [70,50,30,30,30,50,60,70],
    pageFormat: PdfPageFormat.a4,
    defaultFontSize: defaultFontSize, // 👈 pass here
  );
}


 // pdf
 void _generatePdf(BuildContext context) async {
  final headers = [
    'Month', 'Invoices', 'New', 'Used', 'Cash', 'Own-Finance', 'Other-Finance', 'Total Sales'
  ];
  final List<String> reportSTitle = [    ];

  final rows = monthlyTotals.keys.map((monthKey) {
    final total = monthlyTotals[monthKey] ?? 0;
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final newCount = newused[monthKey]?['NEW'] ?? 0;
    final usedCount = newused[monthKey]?['USED'] ?? 0;
    final cashCount = financetype[monthKey]?['CASH'] ?? 0;
    final ownfinCount = financetype[monthKey]?['OWN-FINANCE'] ?? 0;
    final otherfinCount = financetype[monthKey]?['OTHER-FINANCE'] ?? 0;


    final displayMonth =
        DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    return [
      displayMonth, invoices, newCount, usedCount, cashCount, ownfinCount, otherfinCount, total,
    
    ];
  }).toList();
  final defaultFontSize = 8.0; // Or compute scaling based on table width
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
  
    totalColumnIndexes: [1,2,3,4,5,6,7],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.center,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
    
    ],
    columnFormats: [
      'string','int','int','int','int','int','int','decimal',
    ],
    columnWidths: [70,50,30,30,30,50,60,70],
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
    'Month', 'Invoices', 'New', 'Used', 'Cash', 'Own-Finance', 'Other-Finance', 'Total Sales'
  ];
  final List<String> reportSTitle = [    ];

  final rows = monthlyTotals.keys.map((monthKey) {
    final total = monthlyTotals[monthKey] ?? 0;
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final newCount = newused[monthKey]?['NEW'] ?? 0;
    final usedCount = newused[monthKey]?['USED'] ?? 0;
    final cashCount = financetype[monthKey]?['CASH'] ?? 0;
    final ownfinCount = financetype[monthKey]?['OWN-FINANCE'] ?? 0;
    final otherfinCount = financetype[monthKey]?['OTHER-FINANCE'] ?? 0;


    final displayMonth =
        DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    return [
      displayMonth, invoices, newCount, usedCount, cashCount, ownfinCount, otherfinCount, total,
    
    ];
  }).toList();

  final defaultFontSize = 8.0;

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
        reportSTitle: [],
        headers: headers,
        rows: rows,
        pageFormat: PdfPageFormat.a4,
        showTotals: true,
    totalColumnIndexes: [1,2,3,4,5,6,7],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.center,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
    
    ],
    columnFormats: [
      'string','int','int','int','int','int','int','decimal',
    ],
    columnWidths: [70,50,30,30,30,50,60,70],
        defaultFontSize: defaultFontSize,
      );

      return pdfBytes; // ✅ Return Uint8List
    },
  );
}


Future<void> _generateExcel(BuildContext context) async {
  final url = Uri.parse('${ConfigManager.defaultBaseUrl}/api/Excel/GenerateExcel');
  final headers = [
    'Month', 'Invoices', 'New', 'Used', 'Cash', 'Own-Finance', 'Other-Finance', 'Total Sales'
  ];
  final List<String> reportSTitle = [    ];

  final rows = monthlyTotals.keys.map((monthKey) {
    final total = monthlyTotals[monthKey] ?? 0;
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final newCount = newused[monthKey]?['NEW'] ?? 0;
    final usedCount = newused[monthKey]?['USED'] ?? 0;
    final cashCount = financetype[monthKey]?['CASH'] ?? 0;
    final ownfinCount = financetype[monthKey]?['OWN-FINANCE'] ?? 0;
    final otherfinCount = financetype[monthKey]?['OTHER-FINANCE'] ?? 0;


    final displayMonth =
        DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    return [
      displayMonth, invoices, newCount, usedCount, cashCount, ownfinCount, otherfinCount, total,
    
    ];
  }).toList();

  // Prepare totals row (like PDF)
  final summaryRow = [
    'Yearly Total',
    totalInvoices,
    totalnew,
    totalused,
    totalcash,
    totalownfinance,
    totalotherfinance,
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
