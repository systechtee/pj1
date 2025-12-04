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




class vds_2_monthly_sales_report_screen extends StatelessWidget {

  final String monthKey;
  final List<dynamic> sales;



  const vds_2_monthly_sales_report_screen({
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
      final amtStr = item['nettamt']?.toString().replaceAll(',', '').trim() ?? '0';
      totalSales += double.tryParse(amtStr) ?? 0;
    }

    return Scaffold(

      appBar: StandardAppBar(title: "Vehucle Dealer Sales Report - $displayMonth", 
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
                "Vehicle Dealer Sales Summary Report",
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
                  SizedBox(width:100, child: Text("Tran Code", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("Tran Date", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:400, child: Text("Sold Name", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:400, child: Text("Model", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("Amount", style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),

            // Table Rows
		...sales.expand((item) {
  		final code = item['trancode'] ?? '';
 		 final date = item['trandate'] ?? '';
 		 final soldName = item['transoldname'] ?? '';
 		 final amtStr = item['nettamt']?.toString().replaceAll(',', '').trim() ?? '0';
 		 final amount = double.tryParse(amtStr) ?? 0;

 		 const sep = 253;
 		 final newusedList = _split(item['newusedraw'], sep);
 		 final modelList = _split(item['modelnameraw'], sep);

 		 final Map<String, Map<String, int>> modelgroupnewused = {};

		  for (int i = 0; i < modelList.length; i++) {
  		  final model = modelList[i] ?? "";
   		 final newUsed = (newusedList[i] ?? "").toString().toUpperCase();

 		   modelgroupnewused[model] ??= {};
 		   modelgroupnewused[model]![newUsed] =
   		   (modelgroupnewused[model]![newUsed] ?? 0) + 1;
 		 }
                 int counter = 0 ;
 		 return modelgroupnewused.entries.map((entry) {
                   counter++;       // 0 = first model
 		   return Container(
  		    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
   		   decoration:  BoxDecoration(
     		   border: counter == 9999999 ? Border(bottom: BorderSide(color: Colors.grey)) : null ,
  		    ),
               
   		   child: Row(
                   
    		    children: [
      		    SizedBox(width: 100, child: Text(counter == 1 ? code : '')),
       		    SizedBox(width: 100, child: Text(counter == 1 ? date : '')),
        	    SizedBox(width: 400, child: Text(counter == 1 ? soldName : '')),
     		    SizedBox(width: 400,child: Text('${entry.key} : ${entry.value}',style: TextStyle(fontWeight: FontWeight.normal),),),
      		    SizedBox(width: 100,child: Text(counter == 1 ? NumberFormat('#,##0.00').format(amount) : '',textAlign: TextAlign.right,),),
      		  ],
                 
     		 ),
  		  );
 		 });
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
                  SizedBox(width:400, child: Text("Invoices: $totalInvoices", style: const TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:400, child: SizedBox()),
                  SizedBox(width:100, child: Text(NumberFormat('#,##0.00').format(totalSales), style: const TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),

          ],
        ),
       ),
      ),
    );
   },
  ),
 );
 }

 List<String> _split(dynamic raw, int sep) {
  final s = String.fromCharCode(sep);   // convert int -> separator string
  return raw?.toString().split(s) ?? [];
 }

  // report
void _generatePrinter() {
  final headers = ["Code", "Date", "Name", "Model", "Amount (RM)"];
  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['nettamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
  final rows = sales.expand<List<dynamic>>((item) {
  final code = item['trancode']?.toString() ?? '';
  final date = item['trandate']?.toString() ?? '';
  final name = item['transoldname']?.toString() ?? '';
  const sep = 253;

  final newusedList = _split(item['newusedraw'], sep);
  final modelList = _split(item['modelnameraw'], sep);

  final Map<String, Map<String, int>> modelgroupnewused = {};

  for (int i = 0; i < modelList.length; i++) {
    final model = modelList[i] ?? "";
    final newUsed = (newusedList[i] ?? "").toString().toUpperCase();
    modelgroupnewused[model] ??= {};
    modelgroupnewused[model]![newUsed] = (modelgroupnewused[model]![newUsed] ?? 0) + 1;}
    final amt = double.tryParse(item['nettamt']?.toString().replaceAll(',', '').trim() ?? '0') ?? 0.0;
    bool first = true;
  return modelgroupnewused.entries.map<List<dynamic>>((entry) {
    final model = entry.key;
    final counts = entry.value.entries
        .map((e) => "${e.key}=${e.value}")
        .join(", ");
     if (first) {
      first = false;
      return [code, date, name, "$model: $counts", amt];
    }
    return ["", "", "", "$model: $counts", ""];
    });
   }).toList();

  final defaultFontSize = 8.0; // Or compute scaling based on table width
  PrinterHelper.printReport(
    reportTitle1: 'Vehicle Dealer Sales - Monthly Sales For - $displayMonth',
    reportTitle2: "",
    reportTitle3: '',
    reportSTitle: reportSTitle,
    headers: headers,
    rows: rows,
    showTotals: true,
    totalColumnIndexes: [4],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topRight,
    ],
    columnFormats: [
      'string','string','string','string','decimal',
    ],
    columnWidths: [30,30,110,110,30],
    pageFormat: PdfPageFormat.a4.landscape,
    defaultFontSize: defaultFontSize, // 👈 pass here
  );
}



 // pdf
 void _generatePdf(BuildContext context) async {
  final headers = ["Code", "Date", "Name", "Model", "Amount (RM)"];
  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['nettamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
  final rows = sales.expand<List<dynamic>>((item) {
  final code = item['trancode']?.toString() ?? '';
  final date = item['trandate']?.toString() ?? '';
  final name = item['transoldname']?.toString() ?? '';
  const sep = 253;

  final newusedList = _split(item['newusedraw'], sep);
  final modelList = _split(item['modelnameraw'], sep);

  final Map<String, Map<String, int>> modelgroupnewused = {};

  for (int i = 0; i < modelList.length; i++) {
    final model = modelList[i] ?? "";
    final newUsed = (newusedList[i] ?? "").toString().toUpperCase();
    modelgroupnewused[model] ??= {};
    modelgroupnewused[model]![newUsed] = (modelgroupnewused[model]![newUsed] ?? 0) + 1;}
    final amt = double.tryParse(item['nettamt']?.toString().replaceAll(',', '').trim() ?? '0') ?? 0.0;
    bool first = true;
  return modelgroupnewused.entries.map<List<dynamic>>((entry) {
    final model = entry.key;
    final counts = entry.value.entries
        .map((e) => "${e.key}=${e.value}")
        .join(", ");
     if (first) {
      first = false;
      return [code, date, name, "$model: $counts", amt];
    }
    return ["", "", "", "$model: $counts", ""];
    });
   }).toList();

  final defaultFontSize = 8.0; // Or compute scaling based on table width
  final filePath = await PdfHelper.generateReportPdf(
  fileName: 'Vehicle_Dealer_Sales_Monthly_Summary_Report_$displayMonth',
  reportTitle1: 'Vehicle Dealer Sales - Monthly Sales For - $displayMonth',
  reportTitle2: "",
  reportTitle3: '',
  reportSTitle: reportSTitle,
  headers: headers,
  rows: rows,
  pageFormat: PdfPageFormat.a4.landscape, // ✅ landscape PdfPageFormat.a4 if potrait
  showTotals: true,
  
  totalColumnIndexes: [4], // 👈 totals for both invoices & sales
  columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topRight,
   ],
    columnFormats: [
      'string','string','string','string','decimal',
    ],
    columnWidths: [30,30,110,110,30],
  defaultFontSize: defaultFontSize, // 👈 pass here
 );

  // Optional: show success message
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('PDF saved: $filePath')),
  );
 }

// generate email
void _generateEmail(BuildContext context) async {
  final headers = ["Code", "Date", "Name", "Model", "Amount (RM)"];
  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['nettamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
  final rows = sales.expand<List<dynamic>>((item) {
  final code = item['trancode']?.toString() ?? '';
  final date = item['trandate']?.toString() ?? '';
  final name = item['transoldname']?.toString() ?? '';
  const sep = 253;

  final newusedList = _split(item['newusedraw'], sep);
  final modelList = _split(item['modelnameraw'], sep);

  final Map<String, Map<String, int>> modelgroupnewused = {};

  for (int i = 0; i < modelList.length; i++) {
    final model = modelList[i] ?? "";
    final newUsed = (newusedList[i] ?? "").toString().toUpperCase();
    modelgroupnewused[model] ??= {};
    modelgroupnewused[model]![newUsed] = (modelgroupnewused[model]![newUsed] ?? 0) + 1;}
    final amt = double.tryParse(item['nettamt']?.toString().replaceAll(',', '').trim() ?? '0') ?? 0.0;
    bool first = true;
  return modelgroupnewused.entries.map<List<dynamic>>((entry) {
    final model = entry.key;
    final counts = entry.value.entries
        .map((e) => "${e.key}=${e.value}")
        .join(", ");
     if (first) {
      first = false;
      return [code, date, name, "$model: $counts", amt];
    }
    return ["", "", "", "$model: $counts", ""];
    });
   }).toList();

  final defaultFontSize = 8.0;

  EmailHelper.showEmailDialog(
    context,
    reportTitle: 'Vehicle Dealer Sales - Monthly Sales For - $displayMonth',
    sales: sales,
    pdfGenerator: () async {
      // ✅ Use generateReportPdfBytes instead of generateReportPdf
      final pdfBytes = await PdfHelper.generateReportPdfBytes(
        reportTitle1: 'Vehicle Dealer Sales - Monthly Sales For - $displayMonth',
        reportTitle2: "",
        reportTitle3: '',
        reportSTitle: reportSTitle,
        headers: headers,
        rows: rows,
        pageFormat: PdfPageFormat.a4.landscape,
        showTotals: true,
        totalColumnIndexes: [4],
        columnAlignments: [
         pw.Alignment.topLeft,
         pw.Alignment.topLeft,
         pw.Alignment.topLeft,
         pw.Alignment.topLeft,
         pw.Alignment.topRight,
      
        ],
        columnWidths: [30,30,110,110,30],
        columnFormats: ['string','string','string','string','decimal'],
        defaultFontSize: defaultFontSize,
      );

      return pdfBytes; // ✅ Return Uint8List
    },
  );
}


Future<void> _generateExcel(BuildContext context) async {
  final url = Uri.parse('${ConfigManager.defaultBaseUrl}/api/Excel/GenerateExcel');

   final headers = ["Code", "Date", "Name", "Model", "Amount (RM)"];
  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['nettamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
  final rows = sales.expand<List<dynamic>>((item) {
  final code = item['trancode']?.toString() ?? '';
  final date = item['trandate']?.toString() ?? '';
  final name = item['transoldname']?.toString() ?? '';
  const sep = 253;

  final newusedList = _split(item['newusedraw'], sep);
  final modelList = _split(item['modelnameraw'], sep);

  final Map<String, Map<String, int>> modelgroupnewused = {};

  for (int i = 0; i < modelList.length; i++) {
    final model = modelList[i] ?? "";
    final newUsed = (newusedList[i] ?? "").toString().toUpperCase();
    modelgroupnewused[model] ??= {};
    modelgroupnewused[model]![newUsed] = (modelgroupnewused[model]![newUsed] ?? 0) + 1;}
    final amt = double.tryParse(item['nettamt']?.toString().replaceAll(',', '').trim() ?? '0') ?? 0.0;
    bool first = true;
  return modelgroupnewused.entries.map<List<dynamic>>((entry) {
    final model = entry.key;
    final counts = entry.value.entries
        .map((e) => "${e.key}=${e.value}")
        .join(", ");
     if (first) {
      first = false;
      return [code, date, name, "$model: $counts", amt];
    }
    return ["", "", "", "$model: $counts", ""];
    });
   }).toList();


  // Prepare totals row (like PDF)
  final summaryRow = ['Monthly Total','','','',total];


final logoBase64 = GlobalData.branchlogoBytes != null
    ? base64Encode(GlobalData.branchlogoBytes!)
    : null;

 final body = jsonEncode({
  "title": 'Vehicle Dealer Sales - Monthly Sales For - $displayMonth',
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

