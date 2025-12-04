import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import '../utils/printer_helper3.dart';
import '../utils/pdf_helper3.dart';
import '../widgets/report_action_buttons2.dart';
import '../utils/email_helper.dart';
import '../config_manager.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import '../utils/web_download_helper_stub.dart'
    if (dart.library.html) '../utils/web_download_helper_web.dart';
import '../global_data.dart';
import '../widgets/standard_appbar.dart';
import '../utils/display_program_name.dart';
import '../utils/customer_info_service.dart';
import '../utils/msgbox.dart'; // 👈 import your utility

final ddmmyyyy = DateFormat('dd-MM-yyyy');
String _telno ="";
String _address ="";

class hprcp_3_detail_sales_report_screen extends StatefulWidget {
  final String trancode;
  final List<dynamic> sales;

  const hprcp_3_detail_sales_report_screen({
    Key? key,
    required this.trancode,
    required this.sales,
  }) : super(key: key);

  @override
  State<hprcp_3_detail_sales_report_screen> createState() =>
      _hprcp_3_detail_sales_report_screenState();
}

class _hprcp_3_detail_sales_report_screenState
    extends State<hprcp_3_detail_sales_report_screen> {



  void initState() {
    super.initState();
    // 🧠 This runs after the UI finishes loading
   WidgetsBinding.instance.addPostFrameCallback((_) async {
    // final confirmed = await MsgBoxYesNo(context, "Confirm", "Do you want to delete?");
     //if (confirmed) {
     // MsgBox(context, "Result", "You pressed YES");
     //} else {
     // MsgBox(context, "Result", "You pressed NO");
    // }
   });

  }





  double _parseAmount(dynamic val) {
    return double.tryParse(val?.toString().replaceAll(',', '').trim() ?? '0') ?? 0;
  }

  @override

  Widget build(BuildContext context) {
    final totalSales = widget.sales
        .fold<double>(0, (sum, item) => sum + _parseAmount(item['totalpaid']));

    return Scaffold(
      appBar: StandardAppBar(
        title: "Sales Detail Report",
        fileName: getCallerFileName().replaceAll('.dart', ''),
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          final reportContent = SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: isMobile ? constraints.maxWidth * 1.2 : constraints.maxWidth,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: _buildReportBody(context, isMobile, totalSales),
              ),
            ),
          );
         /// MsgBox(context, "Result", "You pressed YES");

           WidgetsBinding.instance.addPostFrameCallback((_) async {
            // MsgBox(context, "Result", "You pressed YES");
          });

        

          final content = isMobile
              ? InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 3.0,
                  boundaryMargin: const EdgeInsets.all(50),
                  panEnabled: true,
                  scaleEnabled: true,
                  child: reportContent,
                )
              : reportContent;

          return Container(
            color: Colors.grey[100],
            padding: const EdgeInsets.all(8),
            alignment: Alignment.topLeft,
            child: Align(
              alignment: Alignment.topLeft,
              child: content,
            ),
          );
        },
      ),
    );
  }

  Widget _buildReportBody(BuildContext context, bool isMobile, double totalSales) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          )
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

           ReportActionButtons2(
              onGeneratePrinter: _generatePrinter,
              onGenerateEmail: () => _generateEmail(context), 
              onGeneratePdf: () => _generatePdf(context),
         
           ),

          const Center(
            child: Text(
              "Loan Receipts Detail",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          for (var entry in widget.sales.asMap().entries)
            _buildSaleSection(entry.key, entry.value, isMobile),
          const Divider(thickness: 2, height: 24),
          _buildTotalRow(isMobile, totalSales),
          const Divider(thickness: 2, height: 48),
        ],
      ),
    );
  }

  /// 🧩 Each sale section with async address fetch
  Widget _buildSaleSection(int index, dynamic item, bool isMobile) {
    const sep = 253;

    final code = item['trancode'] ?? '';
    final soldTo = "DEBTOR";
    final soldCode = item['hireric'] ?? '';
    final soldName = item['name'] ?? '';
    final date = item['trandate'] ?? '';
    final timeInt = int.tryParse(item['trantime'] ?? '0') ?? 0;
    final timeStr = convertSecondsToTime(timeInt);


	final List<String> itemList = [];
	final List<String> descList = [];
	final List<String> amtList  = [];

	//ADD instalment paid
        double camt = 0;
        int cnt = 0;
        // inst amt
        camt = double.tryParse(item['instpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add(item['receiptdesc'] ?? '');
	 amtList.add(item['instpaid']);
        }
        // rebate amt
        camt = double.tryParse(item['rebateamt'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add("Rebate Amount  ${item['rebateamt'] ?? ''}");
	 amtList.add('');
        }
        // postage amt
        camt = double.tryParse(item['postagepaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Postage');
	 amtList.add(item['postagepaid']);
        }
        // ro amt
        camt = double.tryParse(item['ropaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Repossession Order ');
	 amtList.add(item['ropaid']);
        }
        // legal amt
        camt = double.tryParse(item['legalpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Legal Fees ');
	 amtList.add(item['legalpaid']);
        }
        // overdue interest amt
        camt = double.tryParse(item['odpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Overdue Interest ');
	 amtList.add(item['odpaid']);
        }
        //  misc charges
        camt = double.tryParse(item['odpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Miscellaneous Charges ');
	 amtList.add(item['miscpaid']);
        }
        //  early settlement charges
        camt = double.tryParse(item['eschgpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Settlement Charges ');
	 amtList.add(item['eschgpaid']);
        }
        //  rounding
        camt = double.tryParse(item['roundingamt'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Cents Rounding ');
	 amtList.add(item['roundingamt']);
        }


    int count = 0;
    final itemNo = amtList.map((amt) {
      final num = double.tryParse(amt.replaceAll(',', '').trim());
      return (num != null && num > 0) ? (++count).toString() : ' ';
    }).toList();

    
 	final hireradd1 = item['hireradd1'] ?? '';
	final hireradd2 = item['hireradd2'] ?? '';
	final hirerpostcode = item['hirerpostcode'] ?? '';
	final hirercity = item['hirercity'] ?? '';
	final hirerstate = item['hirerstate'] ?? '';

        final fullAddress = "$hireradd1 $hireradd2 $hirerpostcode $hirercity $hirerstate".trim();
	final addrLines = wrapAddress(fullAddress, 40);
	final add1 = hireradd1;
	final add2 = hireradd2;
	final add3 = "$hirerpostcode $hirercity $hirerstate".trim();

        final telno = item['telno'] ?? '';
        final userid = item['userid'] ?? '';
        final paymenttype = item['paymenttype'] ?? '';
        final refno = item['refno'] ?? '';
        final chqno = item['chqno'] ?? '';
        final agrmno = item['agrmno'] ?? '';
        final vehicleno = item['vehicleno'] ?? '';
        final branchcode = item['branchcode'] ?? '';

     

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(
              code,
              soldCode,
              soldName,
              date,
	      timeStr,
              isMobile,
              index,
              add1,
              add2,
              add3,
              telno,
              userid,
              paymenttype,
              refno,
              chqno,
              agrmno,
              vehicleno,
              branchcode,
            ),
            _buildTableHeader(isMobile),
            ...List.generate(
              itemList.length,
              (i) => _buildItemRow(
                i,
                descList,
                amtList,
                itemNo,
                isMobile,
              ),
            ),
            const SizedBox(height: 12),
          ],
        );
 
}

List<String> _split(dynamic raw, int sep) {
  final s = String.fromCharCode(sep);   // convert int -> separator string
  return raw?.toString().split(s) ?? [];
}

  Widget _buildHeaderSection(String code, String soldCode, String soldName,
      String date,String timeStr, bool isMobile, int index, String add1, String add2, String add3, String telno, String userid, String paymenttype, String refno, String chqno,String agrmno,String vehicleno,String branchcode) {
    return Container(
      decoration: BoxDecoration(
        color: index.isEven ? Colors.white : Colors.grey[100],
        border: const Border(bottom: BorderSide(color: Colors.grey)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
         Row(
          children: [
            SizedBox(width: isMobile ? 100 : 150,child: const Text("I/C NO:",style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 620, child: Text(soldCode)),
            SizedBox(width: isMobile ? 100 : 150, child: const Text("Receipt No:",style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 180, child: Text(code)),
          ],
         ),
         Row(
          children: [
            SizedBox(width: isMobile ? 100 : 150,child: const Text("Name:",style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 620, child: Text(soldName)),
            SizedBox(width: isMobile ? 100 : 150, child: const Text("Receipt Date:",style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 180, child: Text("${date} ${timeStr} ")),
          ],
         ),
         Row(
          children: [
            SizedBox(width: isMobile ? 100 : 150,child: const Text("Address:",style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 620, child: Text(add1)),
            SizedBox(width: isMobile ? 100 : 150, child: const Text("User Id:",style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 180, child: Text(userid)),
          ],
         ),
         Row(
          children: [
            SizedBox(width: isMobile ? 100 : 150,child: const Text("", textAlign: TextAlign.left, style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 620, child: Text(add2)),
            SizedBox(width: isMobile ? 100 : 150, child: const Text("Payment Type:",style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 180, child: Text(paymenttype)),
          ],
         ),
         Row(
          children: [
            SizedBox(width: isMobile ? 100 : 150,child: const Text("", textAlign: TextAlign.left, style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 620, child: Text(add3)),
            SizedBox(width: isMobile ? 100 : 150, child: const Text("Reference No:",style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 180, child: Text("${refno ?? ''} ${chqno ?? ''}")),
          ],
         ),      
         Row(
          children: [
            SizedBox(width: isMobile ? 100 : 150,child: const Text("TelNo:", textAlign: TextAlign.left, style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 620, child: Text(add3)),
            SizedBox(width: isMobile ? 100 : 150, child: const Text("Agreement No:",style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 180, child: Text("${agrmno ?? ''}")),
          ],
         ),      
         Row(
          children: [
            SizedBox(width: isMobile ? 100 : 150,child: const Text("Branch:", textAlign: TextAlign.left, style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 620, child: Text(branchcode)),
            SizedBox(width: isMobile ? 100 : 150, child: const Text("Vehicle No:",style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 180, child: Text("${vehicleno ?? ''}")),
          ],
         ),      

         // _headerRow("Address:", address, isMobile),
          _headerRow("TelNo:", telno, isMobile),
        ],
       ),
    );
  }

  Widget _headerRow(String label, String value, bool isMobile) {
    final width = isMobile ? 400.0 : 800.0;
    return SizedBox(
      width: width,
      child: Row(
        children: [
          SizedBox(
              width: isMobile ? 100 : 150,
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildTableHeader(bool isMobile) {
    final itemWidth = 60.0;
    final descWidth = 900.0;
    final amtWidth = 150.0;

    return Container(
      color: Colors.grey[300],
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: [
          SizedBox(width: itemWidth, child: const Text("Item", style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: descWidth, child: const Text("Description", style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: amtWidth, child: const Text("Amount", textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildItemRow(
    int i,
    List<String> descList,
    List<String> amtList,
    List<String> itemNo,
    bool isMobile,
  ) {
    final itemWidth = 60.0;
    final descWidth = 900.0;
    final amtWidth = 150.0;

    String amtText = '';
    if (i < amtList.length) {
      final amtVal = double.tryParse(amtList[i].replaceAll(',', '').trim());
      amtText = (amtVal != null)
          ? NumberFormat('#,##0.00').format(amtVal)
          : ' ';
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: i.isEven ? Colors.white : Colors.grey[50],
        border: const Border(bottom: BorderSide(color: Colors.grey, width: 0.3)),
      ),
      child: Row(
        children: [
          SizedBox(width: itemWidth, child: Text(itemNo[i])),
          SizedBox(width: descWidth, child: Text(i < descList.length ? descList[i] : '')),
          SizedBox(width: amtWidth, child: Text(amtText, textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  Widget _buildTotalRow(bool isMobile, double totalSales) {
    final spacerWidth = 60.0;
    final labelWidth = 900.0;
    final valueWidth = 150.0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      color: Colors.blue[50],
      child: Row(
        children: [
          SizedBox(width: spacerWidth),
          SizedBox(
              width: labelWidth,
              child: const Text("Total",
                  textAlign: TextAlign.right,
                  style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(
            width: valueWidth,
            child: Text(
              NumberFormat('#,##0.00').format(totalSales),
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

List<String> wrapAddress(String text, int maxLen) {
  List<String> lines = [];
  String current = "";
  for (var word in text.split(" ")) {
    if ((current + word).length > maxLen) {
      lines.add(current.trim());
      current = "";
    }
    current += "$word ";
  }
  if (current.trim().isNotEmpty) {
    lines.add(current.trim());
  }
  // Ensure 3 lines always
  while (lines.length < 3) {
    lines.add("");
  }
  return lines;
}

String convertSecondsToTime(int seconds) {
  final duration = Duration(seconds: seconds);
  int hour24 = duration.inHours.remainder(24);
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final secs = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  final period = hour24 >= 12 ? "PM" : "AM";
  int hour12 = hour24 % 12;
  if (hour12 == 0) hour12 = 12; // Midnight or noon fix
  final hourStr = hour12.toString().padLeft(2, '0');
  return "$hourStr:$minutes:$secs $period";
}

  // report
// 🖨️ Print report (full working version)

void _generatePrinter() async {
  const sep = 253;
  final headers = ['Item', 'Description', 'Amount'];
  final item = widget.sales.isNotEmpty ? widget.sales.first : null;
  final code = item?['trancode'] ?? '';
  final date = item?['trandate'] ?? '';
  final soldCode = item?['icno'] ?? '';
  final soldName = item?['name'] ?? '';
  final timeInt = int.tryParse(item['trantime'] ?? '0') ?? 0;
  final timeStr = convertSecondsToTime(timeInt);
 	final hireradd1 = item['hireradd1'] ?? '';
	final hireradd2 = item['hireradd2'] ?? '';
	final hirerpostcode = item['hirerpostcode'] ?? '';
	final hirercity = item['hirercity'] ?? '';
	final hirerstate = item['hirerstate'] ?? '';
        final fullAddress = "$hireradd1 $hireradd2 $hirerpostcode $hirercity $hirerstate".trim();
	final addrLines = wrapAddress(fullAddress, 40);
	final add1 = hireradd1;
	final add2 = hireradd2;
	final add3 = "$hirerpostcode $hirercity $hirerstate".trim();
        final telno = item['telno'] ?? '';
        final userid = item['userid'] ?? '';
        final paymenttype = item['paymenttype'] ?? '';
        final refno = item['refno'] ?? '';
        final chqno = item['chqno'] ?? '';
        final agrmno = item['agrmno'] ?? '';
        final vehicleno = item['vehicleno'] ?? '';
        final branchcode = item['branchcode'] ?? '';

	final List<List<String>> reportSTitle = [
 	 ["I/C NO:", soldCode, "Receipt No:", code],
  	["Name:", soldName, "Receipt Date:", "$date $timeStr"],
 	 ["Address:", add1, "User Id:", userid],
 	 ["", add2, "Payment Type:", paymenttype],
  	["", add3, "Reference No:", "${refno ?? ''} ${chqno ?? ''}"],
 	 ["TelNo:", telno, "Agreement No:", agrmno ?? ""],
 	 ["Branch:", branchcode, "Vehicle No:", vehicleno ?? ""],
	].map((row) => row.map((e) => e.toString()).toList()).toList();

	final List<double> reportSTitleWidths = [
 	 60,   // Column 1: Left label
 	 280,  // Column 2: Left value
 	 60,  // Column 3: Right label
 	 150,  // Column 4: Right value
	];
 	final allRows = <List<dynamic>>[];
 	int itemCounter = 0;   // <-- add this before the for-loop
	final List<String> itemList = [];
	final List<String> descList = [];
	final List<String> amtList  = [];

	//ADD instalment paid
        double camt = 0;
        int cnt = 0;
        // inst amt
        camt = double.tryParse(item['instpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add(item['receiptdesc'] ?? '');
	 amtList.add(item['instpaid']);
        }
        // rebate amt
        camt = double.tryParse(item['rebateamt'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add("Rebate Amount  ${item['rebateamt'] ?? ''}");
	 amtList.add('');
        }
        // postage amt
        camt = double.tryParse(item['postagepaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Postage');
	 amtList.add(item['postagepaid']);
        }
        // ro amt
        camt = double.tryParse(item['ropaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Repossession Order ');
	 amtList.add(item['ropaid']);
        }
        // legal amt
        camt = double.tryParse(item['legalpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Legal Fees ');
	 amtList.add(item['legalpaid']);
        }
        // overdue interest amt
        camt = double.tryParse(item['odpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Overdue Interest ');
	 amtList.add(item['odpaid']);
        }
        //  misc charges
        camt = double.tryParse(item['odpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Miscellaneous Charges ');
	 amtList.add(item['miscpaid']);
        }
        //  early settlement charges
        camt = double.tryParse(item['eschgpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Settlement Charges ');
	 amtList.add(item['eschgpaid']);
        }
        //  rounding
        camt = double.tryParse(item['roundingamt'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Cents Rounding ');
	 amtList.add(item['roundingamt']);
        }
    for (int i = 0; i < itemList.length; i++) {
	final amt = double.tryParse(amtList[i].replaceAll(',', '').trim()) ?? 0;
	final displayAmt = amt == 0 ? '' : amt;
	String displayItem;
	if (amt != 0) {
	 itemCounter++;
 	 displayItem = itemCounter.toString();
	} else {
	  displayItem = '';  // blank for amt = 0
	}
	allRows.add([
	  displayItem,   // Item No
	  descList[i],   // Description (keep)
	  displayAmt,           // Amount (keep or remove?)
	]);
    }
    allRows.add(['', '', '']); // spacer after transaction
  final totalSales = widget.sales.fold<double>(
    0,
    (sum, item) => sum + _parseAmount(item['totalpaid']),
  );

  PrinterHelper3.printReport(
    reportTitle1: 'Loan Receipts Detail',
    reportTitle2: '',
    reportTitle3: '',
    reportSTitle: reportSTitle,
    reportSTitleWidths: reportSTitleWidths, // <-- here
    headers: headers,
    rows: allRows,
    showTotals: true,
    totalColumnIndexes: [2], // sum only the Amount column
    columnAlignments: [
      pw.Alignment.topLeft,   // Item
      pw.Alignment.topLeft,   // Description
       pw.Alignment.topRight,  // Amount
    ],
    columnFormats: ['string', 'string', 'decimal'],
    columnWidths: [60, 400, 100],
    pageFormat: PdfPageFormat.a4,
    defaultFontSize: 8.0,
  );
}

 // pdf
 void _generatePdf(BuildContext context) async {
  const sep = 253;
  final headers = ['Item', 'Description', 'Amount'];
  final item = widget.sales.isNotEmpty ? widget.sales.first : null;
  final code = item?['trancode'] ?? '';
  final date = item?['trandate'] ?? '';
  final soldCode = item?['icno'] ?? '';
  final soldName = item?['name'] ?? '';
  final timeInt = int.tryParse(item['trantime'] ?? '0') ?? 0;
  final timeStr = convertSecondsToTime(timeInt);
 	final hireradd1 = item['hireradd1'] ?? '';
	final hireradd2 = item['hireradd2'] ?? '';
	final hirerpostcode = item['hirerpostcode'] ?? '';
	final hirercity = item['hirercity'] ?? '';
	final hirerstate = item['hirerstate'] ?? '';
        final fullAddress = "$hireradd1 $hireradd2 $hirerpostcode $hirercity $hirerstate".trim();
	final addrLines = wrapAddress(fullAddress, 40);
	final add1 = hireradd1;
	final add2 = hireradd2;
	final add3 = "$hirerpostcode $hirercity $hirerstate".trim();
        final telno = item['telno'] ?? '';
        final userid = item['userid'] ?? '';
        final paymenttype = item['paymenttype'] ?? '';
        final refno = item['refno'] ?? '';
        final chqno = item['chqno'] ?? '';
        final agrmno = item['agrmno'] ?? '';
        final vehicleno = item['vehicleno'] ?? '';
        final branchcode = item['branchcode'] ?? '';

	final List<List<String>> reportSTitle = [
 	 ["I/C NO:", soldCode, "Receipt No:", code],
  	["Name:", soldName, "Receipt Date:", "$date $timeStr"],
 	 ["Address:", add1, "User Id:", userid],
 	 ["", add2, "Payment Type:", paymenttype],
  	["", add3, "Reference No:", "${refno ?? ''} ${chqno ?? ''}"],
 	 ["TelNo:", telno, "Agreement No:", agrmno ?? ""],
 	 ["Branch:", branchcode, "Vehicle No:", vehicleno ?? ""],
	].map((row) => row.map((e) => e.toString()).toList()).toList();

	final List<double> reportSTitleWidths = [
 	 60,   // Column 1: Left label
 	 280,  // Column 2: Left value
 	 60,  // Column 3: Right label
 	 150,  // Column 4: Right value
	];
 	final allRows = <List<dynamic>>[];
 	int itemCounter = 0;   // <-- add this before the for-loop
	final List<String> itemList = [];
	final List<String> descList = [];
	final List<String> amtList  = [];

	//ADD instalment paid
        double camt = 0;
        int cnt = 0;
        // inst amt
        camt = double.tryParse(item['instpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add(item['receiptdesc'] ?? '');
	 amtList.add(item['instpaid']);
        }
        // rebate amt
        camt = double.tryParse(item['rebateamt'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add("Rebate Amount  ${item['rebateamt'] ?? ''}");
	 amtList.add('');
        }
        // postage amt
        camt = double.tryParse(item['postagepaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Postage');
	 amtList.add(item['postagepaid']);
        }
        // ro amt
        camt = double.tryParse(item['ropaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Repossession Order ');
	 amtList.add(item['ropaid']);
        }
        // legal amt
        camt = double.tryParse(item['legalpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Legal Fees ');
	 amtList.add(item['legalpaid']);
        }
        // overdue interest amt
        camt = double.tryParse(item['odpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Overdue Interest ');
	 amtList.add(item['odpaid']);
        }
        //  misc charges
        camt = double.tryParse(item['odpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Miscellaneous Charges ');
	 amtList.add(item['miscpaid']);
        }
        //  early settlement charges
        camt = double.tryParse(item['eschgpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Settlement Charges ');
	 amtList.add(item['eschgpaid']);
        }
        //  rounding
        camt = double.tryParse(item['roundingamt'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Cents Rounding ');
	 amtList.add(item['roundingamt']);
        }
    for (int i = 0; i < itemList.length; i++) {
	final amt = double.tryParse(amtList[i].replaceAll(',', '').trim()) ?? 0;
	final displayAmt = amt == 0 ? '' : amt;
	String displayItem;
	if (amt != 0) {
	 itemCounter++;
 	 displayItem = itemCounter.toString();
	} else {
	  displayItem = '';  // blank for amt = 0
	}
	allRows.add([
	  displayItem,   // Item No
	  descList[i],   // Description (keep)
	  displayAmt,           // Amount (keep or remove?)
	]);
    }
    allRows.add(['', '', '']); // spacer after transaction
  final totalSales = widget.sales.fold<double>(
    0,
    (sum, item) => sum + _parseAmount(item['totalpaid']),
  );

  final defaultFontSize = 8.0; // Or compute scaling based on table width
  final filePath = await PdfHelper3.generateReportPdf(
  fileName: 'Loan_Receipts_$code',
    reportTitle1: 'Loan Receipts Detail',
    reportTitle2: '',
    reportTitle3: '',
    reportSTitle: reportSTitle,
    reportSTitleWidths: reportSTitleWidths, // <-- here
    headers: headers,
    rows: allRows,
    showTotals: true,
    totalColumnIndexes: [2], // sum only the Amount column
    columnAlignments: [
      pw.Alignment.topLeft,   // Item
      pw.Alignment.topLeft,   // Description
       pw.Alignment.topRight,  // Amount
    ],
    columnFormats: ['string', 'string', 'decimal'],
    columnWidths: [60, 400, 100],
    pageFormat: PdfPageFormat.a4,
    defaultFontSize: 8.0,
 );

  // Optional: show success message
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('PDF saved: $filePath')),
  );
 }

// generate email
void _generateEmail(BuildContext context) async {
  const sep = 253;
  final headers = ['Item', 'Description', 'Amount'];
  final item = widget.sales.isNotEmpty ? widget.sales.first : null;
  final code = item?['trancode'] ?? '';
  final date = item?['trandate'] ?? '';
  final soldCode = item?['icno'] ?? '';
  final soldName = item?['name'] ?? '';
  final timeInt = int.tryParse(item['trantime'] ?? '0') ?? 0;
  final timeStr = convertSecondsToTime(timeInt);
 	final hireradd1 = item['hireradd1'] ?? '';
	final hireradd2 = item['hireradd2'] ?? '';
	final hirerpostcode = item['hirerpostcode'] ?? '';
	final hirercity = item['hirercity'] ?? '';
	final hirerstate = item['hirerstate'] ?? '';
        final fullAddress = "$hireradd1 $hireradd2 $hirerpostcode $hirercity $hirerstate".trim();
	final addrLines = wrapAddress(fullAddress, 40);
	final add1 = hireradd1;
	final add2 = hireradd2;
	final add3 = "$hirerpostcode $hirercity $hirerstate".trim();
        final telno = item['telno'] ?? '';
        final userid = item['userid'] ?? '';
        final paymenttype = item['paymenttype'] ?? '';
        final refno = item['refno'] ?? '';
        final chqno = item['chqno'] ?? '';
        final agrmno = item['agrmno'] ?? '';
        final vehicleno = item['vehicleno'] ?? '';
        final branchcode = item['branchcode'] ?? '';

	final List<List<String>> reportSTitle = [
 	 ["I/C NO:", soldCode, "Receipt No:", code],
  	["Name:", soldName, "Receipt Date:", "$date $timeStr"],
 	 ["Address:", add1, "User Id:", userid],
 	 ["", add2, "Payment Type:", paymenttype],
  	["", add3, "Reference No:", "${refno ?? ''} ${chqno ?? ''}"],
 	 ["TelNo:", telno, "Agreement No:", agrmno ?? ""],
 	 ["Branch:", branchcode, "Vehicle No:", vehicleno ?? ""],
	].map((row) => row.map((e) => e.toString()).toList()).toList();

	final List<double> reportSTitleWidths = [
 	 60,   // Column 1: Left label
 	 280,  // Column 2: Left value
 	 60,  // Column 3: Right label
 	 150,  // Column 4: Right value
	];
 	final allRows = <List<dynamic>>[];
 	int itemCounter = 0;   // <-- add this before the for-loop
	final List<String> itemList = [];
	final List<String> descList = [];
	final List<String> amtList  = [];

	//ADD instalment paid
        double camt = 0;
        int cnt = 0;
        // inst amt
        camt = double.tryParse(item['instpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add(item['receiptdesc'] ?? '');
	 amtList.add(item['instpaid']);
        }
        // rebate amt
        camt = double.tryParse(item['rebateamt'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add("Rebate Amount  ${item['rebateamt'] ?? ''}");
	 amtList.add('');
        }
        // postage amt
        camt = double.tryParse(item['postagepaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Postage');
	 amtList.add(item['postagepaid']);
        }
        // ro amt
        camt = double.tryParse(item['ropaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Repossession Order ');
	 amtList.add(item['ropaid']);
        }
        // legal amt
        camt = double.tryParse(item['legalpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Legal Fees ');
	 amtList.add(item['legalpaid']);
        }
        // overdue interest amt
        camt = double.tryParse(item['odpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Overdue Interest ');
	 amtList.add(item['odpaid']);
        }
        //  misc charges
        camt = double.tryParse(item['odpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Miscellaneous Charges ');
	 amtList.add(item['miscpaid']);
        }
        //  early settlement charges
        camt = double.tryParse(item['eschgpaid'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Settlement Charges ');
	 amtList.add(item['eschgpaid']);
        }
        //  rounding
        camt = double.tryParse(item['roundingamt'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         cnt++;
         itemList.add(cnt.toString());
	 descList.add('Cents Rounding ');
	 amtList.add(item['roundingamt']);
        }
    for (int i = 0; i < itemList.length; i++) {
	final amt = double.tryParse(amtList[i].replaceAll(',', '').trim()) ?? 0;
	final displayAmt = amt == 0 ? '' : amt;
	String displayItem;
	if (amt != 0) {
	 itemCounter++;
 	 displayItem = itemCounter.toString();
	} else {
	  displayItem = '';  // blank for amt = 0
	}
	allRows.add([
	  displayItem,   // Item No
	  descList[i],   // Description (keep)
	  displayAmt,           // Amount (keep or remove?)
	]);
    }
    allRows.add(['', '', '']); // spacer after transaction
  final totalSales = widget.sales.fold<double>(
    0,
    (sum, item) => sum + _parseAmount(item['totalpaid']),
  );

  final defaultFontSize = 8.0;

  EmailHelper.showEmailDialog(
    context,
    reportTitle: 'Loan Receipts For - $code',
    sales: widget.sales,
    pdfGenerator: () async {
      // ✅ Use generateReportPdfBytes instead of generateReportPdf
      final pdfBytes = await PdfHelper3.generateReportPdfBytes(
    reportTitle1: 'Loan Receipts Detail',
    reportTitle2: '',
    reportTitle3: '',
    reportSTitle: reportSTitle,
    reportSTitleWidths: reportSTitleWidths, // <-- here
    headers: headers,
    rows: allRows,
    showTotals: true,
    totalColumnIndexes: [2], // sum only the Amount column
    columnAlignments: [
      pw.Alignment.topLeft,   // Item
      pw.Alignment.topLeft,   // Description
       pw.Alignment.topRight,  // Amount
    ],
    columnFormats: ['string', 'string', 'decimal'],
    columnWidths: [60, 400, 100],
    pageFormat: PdfPageFormat.a4,
    defaultFontSize: 8.0,
      );

      return pdfBytes; // ✅ Return Uint8List
    },
  );
}



}
