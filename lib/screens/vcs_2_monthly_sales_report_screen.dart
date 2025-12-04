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




class vcs_2_monthly_sales_report_screen extends StatelessWidget {

  final String monthKey;
  final List<dynamic> sales;

  const vcs_2_monthly_sales_report_screen({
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
      final amtStr = item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0';
      totalSales += double.tryParse(amtStr) ?? 0;
    }

    return Scaffold(

      appBar: StandardAppBar(title: "Monthly Sales Report - $displayMonth", 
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
                "Vehicle Customer Sales - Monthly Sales Summary Report",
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
                  SizedBox(width:300, child: Text("Sold Name", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("New/Used", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:300, child: Text("Brand/Model", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("Finance Type", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("Hp Price", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:110, child: Text("Downpayment", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("Loan Amount", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("Fin Charges", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:100, child: Text("Bal Payable", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:80, child: Text("Period", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:60, child: Text("Rate", style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width:250, child: Text("Monthly Inst", style: TextStyle(fontWeight: FontWeight.bold))),

  
                ],
              ),
            ),

            // Table Rows
            ...sales.map((item) {
              final code = item['trancode'] ?? '';
              final date = item['trandate'] ?? '';
              final soldName = item['transoldname'] ?? '';
              final newused = item['newused'] ?? '';
              final brand = item['brand'] ?? '';
              final model = item['model'] ?? '';
              final transoldtype = item['transoldtype'] ?? '';

              final hppriceStr = item['hpprice']?.toString().replaceAll(',', '').trim() ?? '0';
              final hppriceamount = double.tryParse(hppriceStr) ?? 0;
              final downpaymentStr = item['downpayment']?.toString().replaceAll(',', '').trim() ?? '0';
              final downpaymentamount = double.tryParse(downpaymentStr) ?? 0;
              final loanStr = item['loan']?.toString().replaceAll(',', '').trim() ?? '0';
              final loanamount = double.tryParse(loanStr) ?? 0;

              final period = item['period'] ?? '';

              final rateStr = item['rate']?.toString().replaceAll(',', '').trim() ?? '0';
              final rateamount = double.tryParse(rateStr) ?? 0;
              final finchgStr = item['finchg']?.toString().replaceAll(',', '').trim() ?? '0';
              final finchgamount = double.tryParse(finchgStr) ?? 0;
              final balpayStr = item['balpay']?.toString().replaceAll(',', '').trim() ?? '0';
              final balpayamount = double.tryParse(balpayStr) ?? 0;

              final minstno = item['minstno'] ?? '';
              final linstno = item['linstno'] ?? '';
              final minstamtStr = item['minstamt']?.toString().replaceAll(',', '').trim() ?? '0';
              final minstamtamount = double.tryParse(minstamtStr) ?? 0;
              final linstamtStr = item['linstamt']?.toString().replaceAll(',', '').trim() ?? '0';
              final linstamtamount = double.tryParse(linstamtStr) ?? 0;
              String mdesc = "";
              String perioddesc = "";
              String ratedesc = "";

	      if (transoldtype.toString().toUpperCase() == "CASH") {
               mdesc = "";
               perioddesc = "";
               ratedesc = "";
	      } else
	      {
               mdesc = minstno + ' X ' + NumberFormat('#,##0.00').format(minstamtamount) + ' ' + linstno + ' X ' + NumberFormat('#,##0.00').format(linstamtamount);
               perioddesc = period + 'Mths' ;
               ratedesc = NumberFormat('#,##0.00').format(rateamount) + '%';

	      };


              return Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width:100, child: Text(code)),
                    SizedBox(width:100, child: Text(date)),
                    SizedBox(width:300, child: Text(soldName)),
                    SizedBox(width:100, child: Text(newused)),
                    SizedBox(width:300, child: Text(brand + ' ' +  model)),
                    SizedBox(width:100, child: Text(transoldtype)),
                    SizedBox(width:100, child: Text(NumberFormat('#,##0.00').format(hppriceamount))),
                    SizedBox(width:110, child: Text(NumberFormat('#,##0.00').format(downpaymentamount))),
                    SizedBox(width:100, child: Text(NumberFormat('#,##0.00').format(loanamount))),
                    SizedBox(width:100, child: Text(NumberFormat('#,##0.00').format(finchgamount))),
                    SizedBox(width:100, child: Text(NumberFormat('#,##0.00').format(balpayamount))),
                    SizedBox(width:80, child: Text(perioddesc)),
                    SizedBox(width:100, child: Text(ratedesc)),
                    SizedBox(width:250, child: Align(alignment: Alignment.centerLeft,  child: Text(mdesc,textAlign: TextAlign.left,),),)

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
                  SizedBox(width:300, child: Text("Invoices: $totalInvoices", style: const TextStyle(fontWeight: FontWeight.bold))),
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


  // report
void _generatePrinter() {
  final headers = ["Code", "Date", "Name","New/Used","Brand/Model","Finance Type","Hp Price", "Downpayment","Loan Amount","Fin Charges","Bal Payable","Period","Rate","Monthly Inst"];
  //final headers = ["Code", "Date", "Name"];

  final List<String> reportSTitle = [];
   final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
   final rows = sales.map<List<dynamic>>((item) {
   final code = item['trancode']?.toString() ?? '';
   final date = item['trandate']?.toString() ?? '';
   final name = item['transoldname']?.toString() ?? '';
   final newused = item['newused']?.toString() ?? '';
   final brand = item['brand']?.toString() ?? '';
   final model = item['model']?.toString() ?? '';
   String modeldesc = brand + ' ' + model;
   final transoldtype = item['transoldtype']?.toString() ?? '';
   final hpprice = double.tryParse(item['hpprice']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final downpayment = double.tryParse(item['downpayment']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final loan = double.tryParse(item['loan']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final finchg = double.tryParse(item['finchg']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final balpay = double.tryParse(item['balpay']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final period = item['period']?.toString() ?? '';
   final rate = double.tryParse(item['rate']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final minstno = item['minstno']?.toString() ?? '';
   final linstno = item['linstno']?.toString() ?? '';
   final minstamt = double.tryParse(item['minstamt']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final linstamt = double.tryParse(item['linstamt']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;

   final amt = double.tryParse(item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   String mdesc = "";
   String perioddesc = "";
   String ratedesc = "";

   if (transoldtype.toString().toUpperCase() == "CASH") {
      mdesc = "";
      perioddesc = "";
      ratedesc = "";
   } else
   {
      mdesc = minstno + ' X ' + NumberFormat('#,##0.00').format(minstamt) + ' ' + linstno + ' X ' + NumberFormat('#,##0.00').format(linstamt);
      perioddesc = period + 'Mths' ;
      ratedesc = NumberFormat('#,##0.00').format(rate) + '%';
   };

   return [code, date, name, newused, modeldesc, transoldtype, hpprice, downpayment, loan, finchg, balpay, perioddesc, ratedesc, mdesc,];
   //return [code, date, name];

    }).toList();

  final defaultFontSize = 5.0; // Or compute scaling based on table width
  PrinterHelper.printReport(
    reportTitle1: 'Vehicle Customer Sales - Monthly Sales For - $displayMonth',
    reportTitle2: "",
    reportTitle3: '',
    reportSTitle: reportSTitle,


    headers: headers,
    rows: rows,
    showTotals: true,
    totalColumnIndexes: [6,7,8,9,10],
    columnAlignments: [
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
      pw.Alignment.topRight,
      pw.Alignment.topLeft
 
    ],
    columnFormats: ['string','string','string','string','string','string','decimal','decimal','decimal','decimal','decimal','string','string','string'],
    columnWidths: [90,90,200,110,200,150,100,110,100,100,100,100,100,150],
    //final headers = ["Code", "Date", "Name","New/Used","Brand/Model","Finance Type","Hp Price", "Downpayment","Loan Amount","Fin Charges","Bal Payable","Period","Rate","Monthly Inst"];
  
  //columnFormats: ['string','string','string'],
    //columnWidths: [30,30,110],
    pageFormat: PdfPageFormat.a4.landscape,
    defaultFontSize: defaultFontSize, // 👈 pass here
  );
}


 // pdf
 void _generatePdf(BuildContext context) async {
  final headers = ["Code", "Date", "Name","New/Used","Brand/Model","Finance Type","Hp Price", "Downpayment","Loan Amount","Fin Charges","Bal Payable","Period","Rate","Monthly Inst"];
  final List<String> reportSTitle = [];
  final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
   final rows = sales.map<List<dynamic>>((item) {
   final code = item['trancode']?.toString() ?? '';
   final date = item['trandate']?.toString() ?? '';
   final name = item['transoldname']?.toString() ?? '';
   final newused = item['newused']?.toString() ?? '';
   final brand = item['brand']?.toString() ?? '';
   final model = item['model']?.toString() ?? '';
   String modeldesc = brand + ' ' + model;
   final transoldtype = item['transoldtype']?.toString() ?? '';
   final hpprice = double.tryParse(item['hpprice']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final downpayment = double.tryParse(item['downpayment']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final loan = double.tryParse(item['loan']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final finchg = double.tryParse(item['finchg']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final balpay = double.tryParse(item['balpay']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final period = item['period']?.toString() ?? '';
   final rate = double.tryParse(item['rate']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final minstno = item['minstno']?.toString() ?? '';
   final linstno = item['linstno']?.toString() ?? '';
   final minstamt = double.tryParse(item['minstamt']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final linstamt = double.tryParse(item['linstamt']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;

   final amt = double.tryParse(item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   String mdesc = "";
   String perioddesc = "";
   String ratedesc = "";

   if (transoldtype.toString().toUpperCase() == "CASH") {
      mdesc = "";
      perioddesc = "";
      ratedesc = "";
   } else
   {
      mdesc = minstno + ' X ' + NumberFormat('#,##0.00').format(minstamt) + ' ' + linstno + ' X ' + NumberFormat('#,##0.00').format(linstamt);
      perioddesc = period + 'Mths' ;
      ratedesc = NumberFormat('#,##0.00').format(rate) + '%';
   };

   return [code, date, name, newused, modeldesc, transoldtype, hpprice, downpayment, loan, finchg, balpay, perioddesc, ratedesc, mdesc,];
   //return [code, date, name];

    }).toList();

  final defaultFontSize = 5.0; // Or compute scaling based on table width
  final filePath = await PdfHelper.generateReportPdf(
  fileName: 'Other_Sales_Monthly_Summary_Report_$displayMonth',
    reportTitle1: 'Vehicle Customer Sales - Monthly Sales For - $displayMonth',
  reportTitle2: "",
  reportTitle3: '',
  reportSTitle: [],
  headers: headers,
  rows: rows,
   pageFormat: PdfPageFormat.a4.landscape,
  showTotals: true,
  
    totalColumnIndexes: [6,7,8,9,10],
  columnAlignments: [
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
      pw.Alignment.topRight,
      pw.Alignment.topLeft
   ],
    columnFormats: ['string','string','string','string','string','string','decimal','decimal','decimal','decimal','decimal','string','string','string'],
    columnWidths: [90,90,200,110,200,150,100,110,100,100,100,100,100,150],
  defaultFontSize: defaultFontSize, // 👈 pass here
 );

  // Optional: show success message
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('PDF saved: $filePath')),
  );
 }

// generate email
void _generateEmail(BuildContext context) async {
  final headers = ["Code", "Date", "Name","New/Used","Brand/Model","Finance Type","Hp Price", "Downpayment","Loan Amount","Fin Charges","Bal Payable","Period","Rate","Monthly Inst"];
  final List<String> reportSTitle = [    ];
  final displayMonth = monthKey;
   final rows = sales.map<List<dynamic>>((item) {
   final code = item['trancode']?.toString() ?? '';
   final date = item['trandate']?.toString() ?? '';
   final name = item['transoldname']?.toString() ?? '';
   final newused = item['newused']?.toString() ?? '';
   final brand = item['brand']?.toString() ?? '';
   final model = item['model']?.toString() ?? '';
   String modeldesc = brand + ' ' + model;
   final transoldtype = item['transoldtype']?.toString() ?? '';
   final hpprice = double.tryParse(item['hpprice']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final downpayment = double.tryParse(item['downpayment']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final loan = double.tryParse(item['loan']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final finchg = double.tryParse(item['finchg']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final balpay = double.tryParse(item['balpay']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final period = item['period']?.toString() ?? '';
   final rate = double.tryParse(item['rate']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final minstno = item['minstno']?.toString() ?? '';
   final linstno = item['linstno']?.toString() ?? '';
   final minstamt = double.tryParse(item['minstamt']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final linstamt = double.tryParse(item['linstamt']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;

   final amt = double.tryParse(item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   String mdesc = "";
   String perioddesc = "";
   String ratedesc = "";

   if (transoldtype.toString().toUpperCase() == "CASH") {
      mdesc = "";
      perioddesc = "";
      ratedesc = "";
   } else
   {
      mdesc = minstno + ' X ' + NumberFormat('#,##0.00').format(minstamt) + ' ' + linstno + ' X ' + NumberFormat('#,##0.00').format(linstamt);
      perioddesc = period + 'Mths' ;
      ratedesc = NumberFormat('#,##0.00').format(rate) + '%';
   };

   return [code, date, name, newused, modeldesc, transoldtype, hpprice, downpayment, loan, finchg, balpay, perioddesc, ratedesc, mdesc,];
   //return [code, date, name];

    }).toList();

  final defaultFontSize = 5.0; // Or compute scaling based on table width
  EmailHelper.showEmailDialog(
    context,
    reportTitle: 'Vehicle Customer Sales - Monthly Sales For - $displayMonth',
    sales: sales,
    pdfGenerator: () async {
      // ✅ Use generateReportPdfBytes instead of generateReportPdf
      final pdfBytes = await PdfHelper.generateReportPdfBytes(
        reportTitle1: 'Vehicle Customer Sales - Monthly Sales For - $displayMonth',
        reportTitle2: "",
        reportTitle3: '',
        reportSTitle: [],
        headers: headers,
        rows: rows,
        pageFormat: PdfPageFormat.a4.landscape,
        showTotals: true,
        totalColumnIndexes: [6,7,8,9,10],
        columnAlignments: [
         pw.Alignment.topLeft,
         pw.Alignment.topLeft,
         pw.Alignment.topLeft,
         pw.Alignment.topRight,
      
        ],
        columnFormats: ['string','string','string','string','string','string','decimal','decimal','decimal','decimal','decimal','string','string','string'],
        columnWidths: [90,90,200,110,200,150,100,110,100,100,100,100,100,150],
        defaultFontSize: defaultFontSize,
      );

      return pdfBytes; // ✅ Return Uint8List
    },
  );
}


Future<void> _generateExcel(BuildContext context) async {
  final url = Uri.parse('${ConfigManager.defaultBaseUrl}/api/Excel/GenerateExcel');

  final headers = ["Code", "Date", "Name","New/Used","Brand/Model","Finance Type","Hp Price", "Downpayment","Loan Amount","Fin Charges","Bal Payable","Period","Rate","Monthly Inst"];
 
  final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );
   final displayMonth = monthKey;
   final rows = sales.map<List<dynamic>>((item) {
   final code = item['trancode']?.toString() ?? '';
   final date = item['trandate']?.toString() ?? '';
   final name = item['transoldname']?.toString() ?? '';
   final newused = item['newused']?.toString() ?? '';
   final brand = item['brand']?.toString() ?? '';
   final model = item['model']?.toString() ?? '';
   String modeldesc = brand + ' ' + model;
   final transoldtype = item['transoldtype']?.toString() ?? '';
   final hpprice = double.tryParse(item['hpprice']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final downpayment = double.tryParse(item['downpayment']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final loan = double.tryParse(item['loan']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final finchg = double.tryParse(item['finchg']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final balpay = double.tryParse(item['balpay']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final period = item['period']?.toString() ?? '';
   final rate = double.tryParse(item['rate']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final minstno = item['minstno']?.toString() ?? '';
   final linstno = item['linstno']?.toString() ?? '';
   final minstamt = double.tryParse(item['minstamt']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   final linstamt = double.tryParse(item['linstamt']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;

   final amt = double.tryParse(item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0',) ??0.0;
   String mdesc = "";
   String perioddesc = "";
   String ratedesc = "";

   if (transoldtype.toString().toUpperCase() == "CASH") {
      mdesc = "";
      perioddesc = "";
      ratedesc = "";
   } else
   {
      mdesc = minstno + ' X ' + NumberFormat('#,##0.00').format(minstamt) + ' ' + linstno + ' X ' + NumberFormat('#,##0.00').format(linstamt);
      perioddesc = period + 'Mths' ;
      ratedesc = NumberFormat('#,##0.00').format(rate) + '%';
   };

   return [code, date, name, newused, modeldesc, transoldtype, hpprice, downpayment, loan, finchg, balpay, perioddesc, ratedesc, mdesc,];
   //return [code, date, name];

    }).toList();


  // Prepare totals row (like PDF)
  final summaryRow = ['Monthly Total','','','','','',total];


final logoBase64 = GlobalData.branchlogoBytes != null
    ? base64Encode(GlobalData.branchlogoBytes!)
    : null;

 final body = jsonEncode({
  "title": 'Vehicle Customer Sales - Monthly Sales For - $displayMonth',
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

