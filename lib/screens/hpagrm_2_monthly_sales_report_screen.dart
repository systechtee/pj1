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




class hpagrm_2_monthly_sales_report_screen extends StatelessWidget {

  final String monthKey;
  final List<dynamic> sales;

  const hpagrm_2_monthly_sales_report_screen({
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
      final amtStr = item['loanamt']?.toString().replaceAll(',', '').trim() ?? '0';
      totalSales += double.tryParse(amtStr) ?? 0;
    }

    return Scaffold(

      appBar: StandardAppBar(title: "Monthly Loan Report - $displayMonth", 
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
                "Loan Agreements - Monthly Loan Summary Report",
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
                  SizedBox(width:180, child: Text("Agreement No", style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold))),
                  SizedBox(width:80, child: Text("Agrm Date", style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold))),
                  SizedBox(width:80, child: Text("Comm Date", style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold))),
                  SizedBox(width:300, child: Text("Name", style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold))),
                  SizedBox(width:80, child: Text("Vehicle No", style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold))),
                  SizedBox(width:80, child: Text("New/Used", style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("Model", style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold))),

                  SizedBox(width:100, child: Text("Finance Type", style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold))),
                  SizedBox(width:80, child: Text("HP Price",style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold),textAlign: TextAlign.right,)),
                   SizedBox(width:80, child: Text("D/payment",style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold),textAlign: TextAlign.right,)),
                  SizedBox(width:80, child: Text("Loan Amt",style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold),textAlign: TextAlign.right,)),
                  SizedBox(width:80, child: Text("Int Rate%",style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold),textAlign: TextAlign.right,)),
                   SizedBox(width:80, child: Text("Fin Charges",style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold),textAlign: TextAlign.right,)),
                   SizedBox(width:80, child: Text("Bal Payable",style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold),textAlign: TextAlign.right,)),
                   SizedBox(width:10),
                   SizedBox(width:300, child: Text("Montyly Instalment",style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.bold),textAlign: TextAlign.left,)),
                                
 

                ],
              ),
            ),

            // Table Rows
            ...sales.map((item) {
              final code = item['agrmno'] ?? '';
              final date = item['agrmdate2'] ?? '';
              final commdate = item['commdate2'] ?? '';

              final soldName = item['hirername'] ?? '';
              final vehicleno = item['vehno'] ?? '';
              final newused = item['newused'] ?? '';
              final modelname = "${item['brand'] ?? ''} ${item['model'] ?? ''} ";
              final fintype = item['fintype'] ?? '';
              final fincode = item['fincode'] ?? '';

              final hpprice_amtStr = item['hpprice']?.toString().replaceAll(',', '').trim() ?? '0';
              final hpprice_amount = double.tryParse(hpprice_amtStr) ?? 0;
              final downpayment_amtStr = item['downpayment']?.toString().replaceAll(',', '').trim() ?? '0';
              final downpayment_amount = double.tryParse(downpayment_amtStr) ?? 0;
              final loanamt_amtStr = item['loanamt']?.toString().replaceAll(',', '').trim() ?? '0';
              final loanamt_amount = double.tryParse(loanamt_amtStr) ?? 0;
              final fincharges_amtStr = item['fincharges']?.toString().replaceAll(',', '').trim() ?? '0';
              final fincharges_amount = double.tryParse(fincharges_amtStr) ?? 0;
              final balpay_amtStr = item['balpay']?.toString().replaceAll(',', '').trim() ?? '0';
              final balpay_amount = double.tryParse(balpay_amtStr) ?? 0;

              final period = "${item['period'] ?? ''} mths";
              final intrate = "${item['intrate'] ?? ''} %";
              final monthdesc = "${item['minstno'] ?? ''} x ${item['minstamt'] ?? ''} ${item['linstno'] ?? ''} x ${item['linstamt'] ?? ''}"; 

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey)),
                ),
                child: Row(
                  children: [
                    SizedBox(width:180, child: Text(code, style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.normal))),
                    SizedBox(width:80, child: Text(date, style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.normal))),
                    SizedBox(width:80, child: Text(commdate, style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.normal))),
                    SizedBox(width:300, child: Text(soldName, style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.normal))),
                    SizedBox(width:80, child: Text(vehicleno, style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.normal))),
                    SizedBox(width:80, child: Text(newused, style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.normal))),
                    SizedBox(width:100, child: Text(modelname, style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.normal))),

                    SizedBox(width:100, child: Text("${fintype} ${fincode}", style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.normal))),

                    SizedBox(width:80, child: Text(NumberFormat('#,##0.00').format(hpprice_amount),style: TextStyle(fontWeight: FontWeight.normal),textAlign: TextAlign.right,)),
                    SizedBox(width:80, child: Text(NumberFormat('#,##0.00').format(downpayment_amount),style: TextStyle(fontWeight: FontWeight.normal),textAlign: TextAlign.right,)),
                    SizedBox(width:80, child: Text(NumberFormat('#,##0.00').format(loanamt_amount),style: TextStyle(fontWeight: FontWeight.normal),textAlign: TextAlign.right,)),
                    SizedBox(width:80, child: Text(intrate, style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.normal),textAlign: TextAlign.right,)),
                     SizedBox(width:80, child: Text(NumberFormat('#,##0.00').format(fincharges_amount),style: TextStyle(fontWeight: FontWeight.normal),textAlign: TextAlign.right,)),   
                     SizedBox(width:80, child: Text(NumberFormat('#,##0.00').format(balpay_amount),style: TextStyle(fontWeight: FontWeight.normal),textAlign: TextAlign.right,)),    
                    SizedBox(width:10),                                        
                    SizedBox(width:300, child: Text(monthdesc, style: TextStyle(fontSize: 12 ,fontWeight: FontWeight.normal))),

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
                  SizedBox(width:400, child: Text("loan: $totalInvoices", style: const TextStyle(fontWeight: FontWeight.bold))),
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
  final headers = ["Agreement No", "Agrm Date", "Comm Date", "Name", "Vehicle No" ,"New/Used" ,"Model" ,"Finance Type" ,"HP Price" ,"D/Payment" ,"Loan Amount" ,"Int Rate %" ,"Fin Charges" , "Balance Payable", "Monthly Instalment"];
  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['loanamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
   final rows = sales.map<List<dynamic>>((item) {
   final agrmno = item['agrmno'] ?? '';
   final agrmdate = item['agrmdate2'] ?? '';
   final commdate = item['commdate2'] ?? '';

   final hirername = item['hirername'] ?? '';
   final vehno = item['vehno'] ?? '';
   final newused = item['newused'] ?? '';
   final modelname = "${item['brand'] ?? ''} ${item['model'] ?? ''} ";
   final fintype = "${item['fintype'] ?? ''} ${item['fincode'] ?? ''}";
   

   final hpprice_amtStr = item['hpprice']?.toString().replaceAll(',', '').trim() ?? '0';
   final hpprice_amount = double.tryParse(hpprice_amtStr) ?? 0;
   final downpayment_amtStr = item['downpayment']?.toString().replaceAll(',', '').trim() ?? '0';
   final downpayment_amount = double.tryParse(downpayment_amtStr) ?? 0;
   final loanamt_amtStr = item['loanamt']?.toString().replaceAll(',', '').trim() ?? '0';
   final loanamt_amount = double.tryParse(loanamt_amtStr) ?? 0;
   final fincharges_amtStr = item['fincharges']?.toString().replaceAll(',', '').trim() ?? '0';
   final fincharges_amount = double.tryParse(fincharges_amtStr) ?? 0;
   final balpay_amtStr = item['balpay']?.toString().replaceAll(',', '').trim() ?? '0';
   final balpay_amount = double.tryParse(balpay_amtStr) ?? 0;

   final period = "${item['period'] ?? ''} mths";
   final intrate = "${item['intrate'] ?? ''} %";
   final monthdesc = "${item['minstno'] ?? ''} x ${item['minstamt'] ?? ''} ${item['linstno'] ?? ''} x ${item['linstamt'] ?? ''}"; 

      return [agrmno, agrmdate, commdate, hirername, vehno, newused, modelname, fintype, hpprice_amount, downpayment_amount, loanamt_amount, intrate, fincharges_amount, balpay_amount, monthdesc];
    }).toList();
  final defaultFontSize = 4.0; // Or compute scaling based on table width
  PrinterHelper.printReport(
    reportTitle1: 'Loan Agreements - Monthly Loan For - $displayMonth',
    reportTitle2: "",
    reportTitle3: '',
    reportSTitle: reportSTitle,
    headers: headers,
    rows: rows,
    showTotals: true,
    totalColumnIndexes: [8,9,10,12,13],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topLeft
    ],
    columnFormats: [      'string','string','string','string','string','string','string','string','decimal','decimal','decimal','decimal','decimal','decimal','string'
    ],
    columnWidths: [120,60,60,100,60,60,100,120,60,60,60,60,60,60,100],
    pageFormat: PdfPageFormat.a4.landscape,
    defaultFontSize: defaultFontSize, // 👈 pass here
  );
}


 // pdf
 void _generatePdf(BuildContext context) async {
  final headers = ["Agreement No", "Agrm Date", "Comm Date", "Name", "Vehicle No" ,"New/Used" ,"Model" ,"Finance Type" ,"HP Price" ,"D/Payment" ,"Loan Amount" ,"Int Rate %" ,"Fin Charges" , "Balance Payable", "Monthly Instalment"];
  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['loanamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
   final rows = sales.map<List<dynamic>>((item) {
   final agrmno = item['agrmno'] ?? '';
   final agrmdate = item['agrmdate2'] ?? '';
   final commdate = item['commdate2'] ?? '';

   final hirername = item['hirername'] ?? '';
   final vehno = item['vehno'] ?? '';
   final newused = item['newused'] ?? '';
   final modelname = "${item['brand'] ?? ''} ${item['model'] ?? ''} ";
   final fintype = "${item['fintype'] ?? ''} ${item['fincode'] ?? ''}";
   

   final hpprice_amtStr = item['hpprice']?.toString().replaceAll(',', '').trim() ?? '0';
   final hpprice_amount = double.tryParse(hpprice_amtStr) ?? 0;
   final downpayment_amtStr = item['downpayment']?.toString().replaceAll(',', '').trim() ?? '0';
   final downpayment_amount = double.tryParse(downpayment_amtStr) ?? 0;
   final loanamt_amtStr = item['loanamt']?.toString().replaceAll(',', '').trim() ?? '0';
   final loanamt_amount = double.tryParse(loanamt_amtStr) ?? 0;
   final fincharges_amtStr = item['fincharges']?.toString().replaceAll(',', '').trim() ?? '0';
   final fincharges_amount = double.tryParse(fincharges_amtStr) ?? 0;
   final balpay_amtStr = item['balpay']?.toString().replaceAll(',', '').trim() ?? '0';
   final balpay_amount = double.tryParse(balpay_amtStr) ?? 0;

   final period = "${item['period'] ?? ''} mths";
   final intrate = "${item['intrate'] ?? ''} %";
   final monthdesc = "${item['minstno'] ?? ''} x ${item['minstamt'] ?? ''} ${item['linstno'] ?? ''} x ${item['linstamt'] ?? ''}"; 

      return [agrmno, agrmdate, commdate, hirername, vehno, newused, modelname, fintype, hpprice_amount, downpayment_amount, loanamt_amount, intrate, fincharges_amount, balpay_amount, monthdesc];
    }).toList();
  final defaultFontSize = 4.0; // Or compute scaling based on table width
  final filePath = await PdfHelper.generateReportPdf(
  fileName: 'Loan_Receipts_Monthly_Summary_Report_$displayMonth',
    reportTitle1: 'Loan Agreements - Monthly Loan For - $displayMonth',
    reportTitle2: "",
    reportTitle3: '',
    reportSTitle: reportSTitle,
    headers: headers,
    rows: rows,
    showTotals: true,
    totalColumnIndexes: [8,9,10,12,13],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topLeft
    ],
    columnFormats: [      'string','string','string','string','string','string','string','string','decimal','decimal','decimal','decimal','decimal','decimal','string'
    ],
    columnWidths: [120,60,60,100,60,60,100,120,60,60,60,60,60,60,100],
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
  final headers = ["Agreement No", "Agrm Date", "Comm Date", "Name", "Vehicle No" ,"New/Used" ,"Model" ,"Finance Type" ,"HP Price" ,"D/Payment" ,"Loan Amount" ,"Int Rate %" ,"Fin Charges" , "Balance Payable", "Monthly Instalment"];
  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['loanamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
   final rows = sales.map<List<dynamic>>((item) {
   final agrmno = item['agrmno'] ?? '';
   final agrmdate = item['agrmdate2'] ?? '';
   final commdate = item['commdate2'] ?? '';

   final hirername = item['hirername'] ?? '';
   final vehno = item['vehno'] ?? '';
   final newused = item['newused'] ?? '';
   final modelname = "${item['brand'] ?? ''} ${item['model'] ?? ''} ";
   final fintype = "${item['fintype'] ?? ''} ${item['fincode'] ?? ''}";
   

   final hpprice_amtStr = item['hpprice']?.toString().replaceAll(',', '').trim() ?? '0';
   final hpprice_amount = double.tryParse(hpprice_amtStr) ?? 0;
   final downpayment_amtStr = item['downpayment']?.toString().replaceAll(',', '').trim() ?? '0';
   final downpayment_amount = double.tryParse(downpayment_amtStr) ?? 0;
   final loanamt_amtStr = item['loanamt']?.toString().replaceAll(',', '').trim() ?? '0';
   final loanamt_amount = double.tryParse(loanamt_amtStr) ?? 0;
   final fincharges_amtStr = item['fincharges']?.toString().replaceAll(',', '').trim() ?? '0';
   final fincharges_amount = double.tryParse(fincharges_amtStr) ?? 0;
   final balpay_amtStr = item['balpay']?.toString().replaceAll(',', '').trim() ?? '0';
   final balpay_amount = double.tryParse(balpay_amtStr) ?? 0;

   final period = "${item['period'] ?? ''} mths";
   final intrate = "${item['intrate'] ?? ''} %";
   final monthdesc = "${item['minstno'] ?? ''} x ${item['minstamt'] ?? ''} ${item['linstno'] ?? ''} x ${item['linstamt'] ?? ''}"; 

      return [agrmno, agrmdate, commdate, hirername, vehno, newused, modelname, fintype, hpprice_amount, downpayment_amount, loanamt_amount, intrate, fincharges_amount, balpay_amount, monthdesc];
    }).toList();
  final defaultFontSize = 4.0; // Or compute scaling based on table width

  EmailHelper.showEmailDialog(
    context,
    reportTitle: 'Loan Agreements - Monthly Loan For - $displayMonth',
    sales: sales,
    pdfGenerator: () async {
      // ✅ Use generateReportPdfBytes instead of generateReportPdf
      final pdfBytes = await PdfHelper.generateReportPdfBytes(
    reportTitle1: 'Loan Agreements - Monthly Loan For - $displayMonth',
    reportTitle2: "",
    reportTitle3: '',
    reportSTitle: reportSTitle,
    headers: headers,
    rows: rows,
    showTotals: true,
    totalColumnIndexes: [8,9,10,12,13],
    columnAlignments: [
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topLeft,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topRight,
      pw.Alignment.topLeft
    ],
    columnFormats: [      'string','string','string','string','string','string','string','string','decimal','decimal','decimal','decimal','decimal','decimal','string'
    ],
    columnWidths: [120,60,60,100,60,60,100,120,60,60,60,60,60,60,100],
    pageFormat: PdfPageFormat.a4.landscape,
    defaultFontSize: defaultFontSize, // 👈 pass here
      );

      return pdfBytes; // ✅ Return Uint8List
    },
  );
}


Future<void> _generateExcel(BuildContext context) async {
  final url = Uri.parse('${ConfigManager.defaultBaseUrl}/api/Excel/GenerateExcel');
  final headers = ["Agreement No", "Agrm Date", "Comm Date", "Name", "Vehicle No" ,"New/Used" ,"Model" ,"Finance Type" ,"HP Price" ,"D/Payment" ,"Loan Amount" ,"Int Rate %" ,"Fin Charges" , "Balance Payable", "Monthly Instalment"];
  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['loanamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
   final rows = sales.map<List<dynamic>>((item) {
   final agrmno = item['agrmno'] ?? '';
   final agrmdate = item['agrmdate2'] ?? '';
   final commdate = item['commdate2'] ?? '';

   final hirername = item['hirername'] ?? '';
   final vehno = item['vehno'] ?? '';
   final newused = item['newused'] ?? '';
   final modelname = "${item['brand'] ?? ''} ${item['model'] ?? ''} ";
   final fintype = "${item['fintype'] ?? ''} ${item['fincode'] ?? ''}";
   

   final hpprice_amtStr = item['hpprice']?.toString().replaceAll(',', '').trim() ?? '0';
   final hpprice_amount = double.tryParse(hpprice_amtStr) ?? 0;
   final downpayment_amtStr = item['downpayment']?.toString().replaceAll(',', '').trim() ?? '0';
   final downpayment_amount = double.tryParse(downpayment_amtStr) ?? 0;
   final loanamt_amtStr = item['loanamt']?.toString().replaceAll(',', '').trim() ?? '0';
   final loanamt_amount = double.tryParse(loanamt_amtStr) ?? 0;
   final fincharges_amtStr = item['fincharges']?.toString().replaceAll(',', '').trim() ?? '0';
   final fincharges_amount = double.tryParse(fincharges_amtStr) ?? 0;
   final balpay_amtStr = item['balpay']?.toString().replaceAll(',', '').trim() ?? '0';
   final balpay_amount = double.tryParse(balpay_amtStr) ?? 0;

   final period = "${item['period'] ?? ''} mths";
   final intrate = "${item['intrate'] ?? ''} %";
   final monthdesc = "${item['minstno'] ?? ''} x ${item['minstamt'] ?? ''} ${item['linstno'] ?? ''} x ${item['linstamt'] ?? ''}"; 

      return [agrmno, agrmdate, commdate, hirername, vehno, newused, modelname, fintype, hpprice_amount, downpayment_amount, loanamt_amount, intrate, fincharges_amount, balpay_amount, monthdesc];
    }).toList();


  // Prepare totals row (like PDF)
  final summaryRow = ['Monthly Total','','','','','','','','','',total];


final logoBase64 = GlobalData.branchlogoBytes != null
    ? base64Encode(GlobalData.branchlogoBytes!)
    : null;

 final body = jsonEncode({
  "title": 'Loan Agreements - Monthly Loan For - $displayMonth',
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

