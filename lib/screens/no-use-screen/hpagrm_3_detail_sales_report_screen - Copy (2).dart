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

class hpagrm_3_detail_sales_report_screen extends StatefulWidget {
  final String trancode;
  final List<dynamic> sales;

  const hpagrm_3_detail_sales_report_screen({
    Key? key,
    required this.trancode,
    required this.sales,
  }) : super(key: key);

  @override
  State<hpagrm_3_detail_sales_report_screen> createState() =>
      _hpagrm_3_detail_sales_report_screenState();
}

class _hpagrm_3_detail_sales_report_screenState
    extends State<hpagrm_3_detail_sales_report_screen> {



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
              "Loan Agreements Detail",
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

              final agrmno = item['agrmno'] ?? '';
              final agrmdate = item['agrmdate2'] ?? '';
              final commdate = item['commdate2'] ?? '';
	      final hirericno = item['hirericno'] ?? '';
              final hirername = item['hirername'] ?? '';
              final vehno = item['vehno'] ?? '';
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
             final branchcode = item['branchcode'] ?? '';
             final dealercode = "${item['dealercode'] ?? ''} ${item['dealername'] ?? ''}";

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
        final hirertelno = item['hirertelno'] ?? '';

 	final f510 = item['f510'] ?? '';
 	final f511 = item['f511'] ?? '';
 	final f512 = item['f512'] ?? '';
 	final f513 = item['f513'] ?? '';
 	final f514 = item['f514'] ?? '';
 	final f515 = item['f515'] ?? '';
 	final f516 = item['f516'] ?? '';
 	final f517 = item['f517'] ?? '';
 	final f519 = item['f519'] ?? '';
 	final f520 = item['f520'] ?? '';


	final List<String> instnoList = [];
	final List<String> instdateList = [];
	final List<String> instamtList  = [];
	final List<String> rcpnoList  = [];
	final List<String> rcpdateList  = [];
	final List<String> rcpamtList  = [];
	final List<String> balamtList  = [];

	 final sep253 = String.fromCharCode(253);
 	 final sep252 = String.fromCharCode(252);

 	 List<String> s253(String raw) =>
     	 raw.split(sep253).where((e) => e.trim().isNotEmpty).toList();

 	 List<String> s252(String raw) =>
     	 raw.isEmpty ? [] : raw.split(sep252).where((e) => e.trim().isNotEmpty).toList();

 	// DateTime? d3(String raw) {
  	// final n = int.tryParse(raw.trim());
   	// if (n == null) return null;
   	// return DateTime(1967, 12, 31).add(Duration(days: n));
 	// }

	String d3(String raw) {
	  final n = int.tryParse(raw.trim());
 	 if (n == null) return ""; // return empty string if invalid
  	final dt = DateTime(1967, 12, 31).add(Duration(days: n));
 	 return DateFormat('dd-MM-yyyy').format(dt);
	}
         final  List<String> f510List = s253(f510);
 	 final  List<String> f511List = s253(f511);
  	 final  List<String> f512List = s253(f512);
  	 final  List<String> f513List = s253(f513);
  	 final  List<String> f515List = s253(f515);
  	 final  List<String> f516List = s253(f516);
  	 final  List<String> f517List = s253(f517);

         final f510count = f510List.length;
 

	for (int i = 0; i < f510count; i++) {

         instnoList.add(f511List[i] ?? '');
	 instdateList.add(d3(f512List[i]) ?? '');
	 instamtList.add(f513List[i] ?? '');

         final fs515List = s252(f515List[i]);
         final fs516List = s252(f516List[i]);
         final fs517List = s252(f517List[i]);

         final fs515count = fs515List.length;
	 if (fs515count == 0) {
            rcpnoList.add('');
            rcpdateList.add('');
            rcpamtList.add('');
            balamtList.add('');

	 } else {
 	  for (int i2 = 0; i2 < fs515count; i2++) {
  	   if (i2 == 0) {
            rcpnoList.add(fs515List[i2] ?? '');
            rcpdateList.add(d3(fs516List[i2]) ?? '');
            rcpamtList.add(fs517List[i2] ?? '');
            balamtList.add('');
           } else {
            rcpnoList.add('');
            rcpdateList.add('');
            rcpamtList.add('');
            balamtList.add('');
            rcpnoList.add(fs515List[i2] ?? '');
            rcpdateList.add(d3(fs516List[i2]) ?? '');
            rcpamtList.add(fs517List[i2] ?? '');
            balamtList.add('');
           }
 	  }

	 }

	}

 


  // Prepare widgets for rendering instalment + payments
  final numberFormat = NumberFormat('#,##0.00');
  final List<Widget> instalmentWidgets = [];




	//ADD instalment paid
        double camt = 0;
        int cnt = 0;
        // inst amt
        //camt = double.tryParse(item['instpaid'].toString().replaceAll(',', '')) ?? 0;
	//if (camt != 0) {
        // cnt++;
        // itemList.add(cnt.toString());
	 //descList.add(item['receiptdesc'] ?? '');
	 //amtList.add(item['instpaid']);
       // }



    int count = 0;
    final itemNo = instamtList.map((amt) {
      final num = double.tryParse(amt.replaceAll(',', '').trim());
      return (num != null && num > 0) ? (++count).toString() : ' ';
    }).toList();
    

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(
	      index,
	      isMobile,
              agrmno,
              agrmdate,
              commdate,
              hirericno,
              hirername,
	      vehno,
              newused,
              modelname,
              fintype,
              fincode,
              branchcode,
              dealercode,
              hpprice_amount,
              downpayment_amount,
              loanamt_amount,
              fincharges_amount,
              balpay_amount,
              period,
              intrate,
              monthdesc,
              add1,
              add2,
              add3,
              hirertelno,


            ),
            _buildTableHeader(isMobile),
	 
           ...List.generate(
             instnoList.length,
             (i) => _buildItemRow(
              i,
               instnoList,
               instdateList,
               instamtList,
               isMobile,
             ),
          ),


            const SizedBox(height: 12),
          ],
        );
 
}

//List<String> _split(dynamic raw, int sep) {
  //final s = String.fromCharCode(sep);   // convert int -> separator string
  //return raw?.toString().split(s) ?? [];
//}



  Widget _buildHeaderSection(int index, bool isMobile, String agrmno, String agrmdate, String commdate,
       String hirericno, String hirername, String vehno, String newused,String modelname,String fintype,String fincode,String branchcode,String dealercode,double hpprice_amount,double downpayment_amount,double loanamt_amount,double fincharges_amount,double balpay_amount,String period,String intrate,String monthdesc,String add1,String add2,String add3,String hirertelno) {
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
            SizedBox(width: 110, child: const Text("Vehicle No",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(vehno,style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold) )),
            SizedBox(width: 110, child: const Text("Finance Type",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
	    SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(fintype,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal))),
          ],
         ),

         Row(
          children: [
            SizedBox(width: 110, child: const Text("Agreement No",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(agrmno,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal) )),
            SizedBox(width: 110, child: const Text("Finance Code",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
	    SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(fincode,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal))),
          ],
         ),

         Row(
          children: [
            SizedBox(width: 110, child: const Text("Agreement Date",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(agrmdate,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal) )),
            SizedBox(width: 110, child: const Text("Branch Code",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
	    SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(branchcode,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal))),
          ],
         ),

         Row(
          children: [
            SizedBox(width: 110, child: const Text("Commence Date",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(commdate,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal) )),
            SizedBox(width: 110, child: const Text("Dealer Code",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
	    SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(dealercode,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal))),
          ],
         ),

         Row(
          children: [
            SizedBox(width: 110, child: const Text("Hirer I/C No",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(hirericno,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal) )),
            SizedBox(width: 110, child: const Text("HP Price",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
	    SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(NumberFormat('#,##0.00').format(hpprice_amount),style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal))),
          ],
         ),

         Row(
          children: [
            SizedBox(width: 110, child: const Text("Hirer Name",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(hirername,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal) )),
            SizedBox(width: 110, child: const Text("Downpayment",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
	    SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(NumberFormat('#,##0.00').format(downpayment_amount),style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal))),
          ],
         ),

         Row(
          children: [
            SizedBox(width: 110, child: const Text("Address",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(add1,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal) )),
            SizedBox(width: 110, child: const Text("Loan Amount",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
	    SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(NumberFormat('#,##0.00').format(loanamt_amount),style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal))),
          ],
         ),

         Row(
          children: [
            SizedBox(width: 110, child: const Text("",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(add2,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal) )),
            SizedBox(width: 110, child: const Text("Finance Charges",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
	    SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(NumberFormat('#,##0.00').format(fincharges_amount),style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal))),
          ],
         ),

         Row(
          children: [
            SizedBox(width: 110, child: const Text("",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(add3,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal) )),
            SizedBox(width: 110, child: const Text("Balance Payable",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
	    SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(NumberFormat('#,##0.00').format(balpay_amount),style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal))),
          ],
         ),

         Row(
          children: [
            SizedBox(width: 110, child: const Text("Telephone No",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(hirertelno,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal) )),
            SizedBox(width: 110, child: const Text("Period Finance",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
	    SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(period,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal))),
          ],
         ),

         Row(
          children: [
            SizedBox(width: 110, child: const Text("Model",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(modelname,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal) )),
            SizedBox(width: 110, child: const Text("Interest Rate",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
	    SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(intrate,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal))),
          ],
         ),

         Row(
          children: [
            SizedBox(width: 110, child: const Text("New/Used",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(newused,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal) )),
            SizedBox(width: 110, child: const Text("Monthly Inst",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
	    SizedBox(width: 10, child: const Text(":",style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold))),
            SizedBox(width: 600, child: Text(monthdesc,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal))),
          ],
         ),





        ],
       ),
    );
  }


  Widget _buildTableHeader(bool isMobile) {
    return Container(
      color: Colors.grey[300],
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: [
          SizedBox(width: 60, child: const Text("Inst No", textAlign: TextAlign.center ,style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 100, child: const Text("Due Date", textAlign: TextAlign.left,style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 100, child: const Text("Inst Amt ", textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold))),
	  SizedBox(width: 10),
          SizedBox(width: 140, child: const Text("Receipt No", textAlign: TextAlign.left, style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 100, child: const Text("Receipt Date", textAlign: TextAlign.left, style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 100, child: const Text("Receipt Amt", textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 100, child: const Text("Balance Amt", textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold))),

        ],
      ),
    );
  }

  Widget _buildItemRow(
    int i,
    List<String> instnoList,
    List<String> instdateList,
    List<String> instamtList,
    bool isMobile,
  ) {
    String amtText = '';
    if (i < instamtList.length) {
      final amtVal = double.tryParse(instamtList[i].replaceAll(',', '').trim());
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
          SizedBox(width: 60, child: Text(i < instnoList.length ? instnoList[i] : '' , textAlign: TextAlign.center,)),
          SizedBox(width: 100, child: Text(i < instdateList.length ? instdateList[i] : '' , textAlign: TextAlign.left,)),
          SizedBox(width: 100, child: Text(amtText, textAlign: TextAlign.right)),
	  SizedBox(width: 10),

        ],
      ),
    );
  }

  Widget _buildTotalRow(bool isMobile, double totalSales) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      color: Colors.blue[50],
      child: Row(
        children: [
          SizedBox(width: 60),
          SizedBox(width: 100,child: const Text("Total",textAlign: TextAlign.right,style:TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 100,child: Text(NumberFormat('#,##0.00').format(totalSales),textAlign:TextAlign.right,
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
    reportTitle1: 'Loan Agreements Detail',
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
    reportTitle1: 'Loan Agreements Detail',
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
    reportTitle: 'Loan Agreements For - $code',
    sales: widget.sales,
    pdfGenerator: () async {
      // ✅ Use generateReportPdfBytes instead of generateReportPdf
      final pdfBytes = await PdfHelper3.generateReportPdfBytes(
    reportTitle1: 'Loan Agreements Detail',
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
