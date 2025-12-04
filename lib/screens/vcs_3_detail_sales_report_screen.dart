import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import '../utils/printer_helper2.dart';
import '../utils/pdf_helper.dart';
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

class vcs_3_detail_sales_report_screen extends StatefulWidget {
  final String trancode;
  final List<dynamic> sales;

  const vcs_3_detail_sales_report_screen({
    Key? key,
    required this.trancode,
    required this.sales,
  }) : super(key: key);

  @override
  State<vcs_3_detail_sales_report_screen> createState() =>
      _vcs_3_detail_sales_report_screenState();
}

class _vcs_3_detail_sales_report_screenState
    extends State<vcs_3_detail_sales_report_screen> {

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
        .fold<double>(0, (sum, item) => sum + _parseAmount(item['tranamt']));

    return Scaffold(
      appBar: StandardAppBar(
        title: "Vehicle Customer Sales Detail Report",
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
              "Vehicle Customer Sales Detail",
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
    double camt = 0;
    final code = item['trancode'] ?? '';
    final soldTo = 'DEBTOR';
    final soldCode = item['transoldcode'] ?? '';
    final soldName = item['transoldname'] ?? '';
    final date = item['trandate'] ?? '';

	final List<String> itemList = [];
	final List<String> descList = [];
	final List<String> qtyList  = [];
	final List<String> uprsList = [];
	final List<String> amtList  = [];

	//ADD VEHICLE PRICE
        itemList.add("001");
	descList.add(item['brand'] + ' ' + item['model'] + ' ' + item['newused'] + ' ' + item['colour']);
	qtyList.add("1");
	uprsList.add(item['vehsprice']);
	amtList.add(item['vehsprice']);
	//ADD VEHICLE DETAIL
        itemList.add("");
	descList.add(item['vehno'] + ' ' + item['engno'] + ' ' + item['chsno']);
	qtyList.add("");
	uprsList.add("");
	amtList.add("");

	//ADD FINANCE TYPE DETAIL
        itemList.add("");
	descList.add(item['transoldtype'] + ' ' + item['transoldto']);
	qtyList.add("");
	uprsList.add("");
	amtList.add("");

	//ADD ROADTAX
        camt = double.tryParse(item['roadtax'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Roadtax - " + item['roadtaxdesc']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD INSURANCE MOTOR
        camt = double.tryParse(item['insuran'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Insurance Motor - " + item['insurandesc'] + ' ' + item['motorsuminsured']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD INSURANCE PA
        camt = double.tryParse(item['pa'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Insurance PA- " + item['pasuminsured']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD JPJ REG FEE
        camt = double.tryParse(item['regfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("JPJ / Transfer Fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD number plate
        camt = double.tryParse(item['noplate'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("No Plate " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD accessories
        camt = double.tryParse(item['accessories'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Accessories " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD Extended Warranty
        camt = double.tryParse(item['ewarranty'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Extended Warranty " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD commissioner oath
        camt = double.tryParse(item['coath'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("commissioner oath " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD inspection fee
        camt = double.tryParse(item['inspectionfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Inspection fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD ownership claim
        camt = double.tryParse(item['ownership'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Ownership claim " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD stamping fee
        camt = double.tryParse(item['stampingfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Stamping fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD Handling fee
        camt = double.tryParse(item['handlingfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Handling fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD discount
        camt = double.tryParse(item['discount'].toString().replaceAll(',', '')) ?? 0;
        camt += double.tryParse(item['hpdiscount'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Discount " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}

	//ADD SST/GST
        camt = double.tryParse(item['sstamt'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("SST " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD rounding
        camt = double.tryParse(item['rounding'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Cent Rounding " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}

        // add for own-finance and other-finance
	if (item['transoldtype']?.toString().toUpperCase()  != "CASH") {
         // add total price
         itemList.add("");
  	 descList.add("Total Price " + item['tranamt']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add downpayment
         itemList.add("");
  	 descList.add("Downpayment " + item['downpayment']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add loan amt
         itemList.add("");
  	 descList.add("Loan Amount " + item['loan']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add loan period
         itemList.add("");
  	 descList.add("Period And Rate " + item['period'] + 'Months' + item['rate'] + '%'  );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add finance charges 
         itemList.add("");
  	 descList.add("Finance Charges " + item['finchg']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add balance payable
         itemList.add("");
  	 descList.add("Balance Payable " + item['balpay']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add repayment month
         itemList.add("");
  	 descList.add("Instalment " + item['minstno'] + ' X ' + item['minstamt'] + ' ' +  item['linstno'] + ' X ' + item['linstamt'] );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");


	}

    int count = 0;
    final itemNo = amtList.map((amt) {
      final num = double.tryParse(amt.replaceAll(',', '').trim());
      return (num != null && num > 0) ? (++count).toString() : ' ';
    }).toList();

    // 🧠 Fetch address from reusable service
    return FutureBuilder<Map<String, String>>(
      future: CustomerInfoService.getCustomerInfo(soldCode, soldTo),
      builder: (context, snapshot) {
        final data = snapshot.data ?? {'address': '', 'telno': ''};
        final address = data['address'] ?? '';
        final telno = data['telno'] ?? '';
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        _telno =telno;
        _address =address;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(
              code,
              soldCode,
              soldName,
              date,
              isMobile,
              index,
              isLoading ? 'Loading address...' : address,
              telno,
            ),
            _buildTableHeader(isMobile),
            ...List.generate(
              itemList.length,
              (i) => _buildItemRow(
                i,
                descList,
                qtyList,
                uprsList,
                amtList,
                itemNo,
                isMobile,
              ),
            ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }

List<String> _split(dynamic raw, int sep) {
  final s = String.fromCharCode(sep);   // convert int -> separator string
  return raw?.toString().split(s) ?? [];
}


  Widget _buildHeaderSection(String code, String soldCode, String soldName,
      String date, bool isMobile, int index, String address, String telno) {
    return Container(
      decoration: BoxDecoration(
        color: index.isEven ? Colors.white : Colors.grey[100],
        border: const Border(bottom: BorderSide(color: Colors.grey)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _headerRow("Tran Code:", code, isMobile),
          _headerRow("Tran Date:", date, isMobile),
          _headerRow("Sold Code:", soldCode, isMobile),
          _headerRow("Sold Name:", soldName, isMobile),
          _headerRow("Address:", address, isMobile),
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
    final descWidth = 480.0;
    final qtyWidth = 150.0;
    final priceWidth = 150.0;
    final amtWidth = 150.0;

    return Container(
      color: Colors.grey[300],
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: [
          SizedBox(width: itemWidth, child: const Text("Item", style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: descWidth, child: const Text("Description", style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: qtyWidth, child: const Text("Quantity", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: priceWidth, child: const Text("Unit Price", textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: amtWidth, child: const Text("Amount", textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildItemRow(
    int i,
    List<String> descList,
    List<String> qtyList,
    List<String> uprsList,
    List<String> amtList,
    List<String> itemNo,
    bool isMobile,
  ) {
    final itemWidth = 60.0;
    final descWidth = 480.0;
    final qtyWidth = 150.0;
    final priceWidth = 150.0;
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
          SizedBox(width: qtyWidth, child: Text(i < qtyList.length ? qtyList[i] : '', textAlign: TextAlign.center)),
          SizedBox(width: priceWidth, child: Text(i < uprsList.length ? uprsList[i] : '', textAlign: TextAlign.right)),
          SizedBox(width: amtWidth, child: Text(amtText, textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  Widget _buildTotalRow(bool isMobile, double totalSales) {
    final spacerWidth = 690.0;
    final labelWidth = 150.0;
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


void _generatePrinter() async {
  const sep = 253;
  final headers = ['Item', 'Description', 'Qty', 'Unit Price', 'Amount'];
 
  final first = widget.sales.isNotEmpty ? widget.sales.first : null;
  final code = first?['trancode'] ?? '';
  final date = first?['trandate'] ?? '';
  final soldCode = first?['transoldcode'] ?? '';
  final soldName = first?['transoldname'] ?? '';
 
  final reportSTitle = [
    'Tran Code: $code',
    'Tran Date: $date',
    'Sold Code: $soldCode',
    'Sold Name: $soldName',
    'Address: $_address',
    'TelNo: $_telno',
  ];

  final allRows = <List<dynamic>>[];
  int itemCounter = 0;   // <-- add this before the for-loop

  for (var sale in widget.sales) {

        double camt = 0;
	final List<String> itemList = [];
	final List<String> descList = [];
	final List<String> qtyList  = [];
	final List<String> uprsList = [];
	final List<String> amtList  = [];

	//ADD VEHICLE PRICE
        itemList.add("001");
	descList.add(sale['brand'] + ' ' + sale['model'] + ' ' + sale['newused'] + ' ' + sale['colour']);
	qtyList.add("1");
	uprsList.add(sale['vehsprice']);
	amtList.add(sale['vehsprice']);
	//ADD VEHICLE DETAIL
        itemList.add("");
	descList.add(sale['vehno'] + ' ' + sale['engno'] + ' ' + sale['chsno']);
	qtyList.add("");
	uprsList.add("");
	amtList.add("");

	//ADD FINANCE TYPE DETAIL
        itemList.add("");
	descList.add(sale['transoldtype'] + ' ' + sale['transoldto']);
	qtyList.add("");
	uprsList.add("");
	amtList.add("");

	//ADD ROADTAX
        camt = double.tryParse(sale['roadtax'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Roadtax - " + sale['roadtaxdesc']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD INSURANCE MOTOR
        camt = double.tryParse(sale['insuran'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Insurance Motor - " + sale['insurandesc'] + ' ' + sale['motorsuminsured']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD INSURANCE PA
        camt = double.tryParse(sale['pa'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Insurance PA- " + sale['pasuminsured']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD JPJ REG FEE
        camt = double.tryParse(sale['regfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("JPJ / Transfer Fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD number plate
        camt = double.tryParse(sale['noplate'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("No Plate " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD accessories
        camt = double.tryParse(sale['accessories'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Accessories " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD Extended Warranty
        camt = double.tryParse(sale['ewarranty'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Extended Warranty " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD commissioner oath
        camt = double.tryParse(sale['coath'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("commissioner oath " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD inspection fee
        camt = double.tryParse(sale['inspectionfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Inspection fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD ownership claim
        camt = double.tryParse(sale['ownership'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Ownership claim " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD stamping fee
        camt = double.tryParse(sale['stampingfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Stamping fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD Handling fee
        camt = double.tryParse(sale['handlingfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Handling fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD discount
        camt = double.tryParse(sale['discount'].toString().replaceAll(',', '')) ?? 0;
        camt += double.tryParse(sale['hpdiscount'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Discount " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}

	//ADD SST/GST
        camt = double.tryParse(sale['sstamt'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("SST " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD rounding
        camt = double.tryParse(sale['rounding'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Cent Rounding " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}

        // add for own-finance and other-finance
	if (sale['transoldtype']?.toString().toUpperCase()  != "CASH") {
         // add total price
         itemList.add("");
  	 descList.add("Total Price " + sale['tranamt']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add downpayment
         itemList.add("");
  	 descList.add("Downpayment " + sale['downpayment']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add loan amt
         itemList.add("");
  	 descList.add("Loan Amount " + sale['loan']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add loan period
         itemList.add("");
  	 descList.add("Period And Rate " + sale['period'] + 'Months' + sale['rate'] + '%'  );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add finance charges 
         itemList.add("");
  	 descList.add("Finance Charges " + sale['finchg']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add balance payable
         itemList.add("");
  	 descList.add("Balance Payable " + sale['balpay']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add repayment month
         itemList.add("");
  	 descList.add("Instalment " + sale['minstno'] + ' X ' + sale['minstamt'] + ' ' +  sale['linstno'] + ' X ' + sale['linstamt'] );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");

	}
    for (int i = 0; i < itemList.length; i++) {
     final qty = double.tryParse(qtyList[i].replaceAll(',', '').trim()) ?? 0;
     final uprs = double.tryParse(uprsList[i].replaceAll(',', '').trim()) ?? 0;
     final amt = double.tryParse(amtList[i].replaceAll(',', '').trim()) ?? 0;
     final displayAmt = amt == 0 ? '' : amt;
	String displayItem;
	if (amt != 0) {
 	 itemCounter++;
  	displayItem = itemCounter.toString();
	} else {
	  displayItem = '';  // blank for amt = 0
	}
	final displayQty  = qty == 0 ? '' : qty;
	final displayUprs = uprs == 0 ? '' : uprs;

	allRows.add([
 	 displayItem,   // Item No
 	 descList[i],   // Description (keep)
 	 displayQty,    // Qty
 	 displayUprs,   // Unit Price
 	 displayAmt,           // Amount (keep or remove?)
	]);

      // Optional multi-line description
      final extraDesc = sale['extradesc']?[i];
      if (extraDesc != null && extraDesc.isNotEmpty) {
        for (var line in extraDesc.split('\n')) {
          allRows.add(['', line, '', '', '']);
        }
      }
    }

    allRows.add(['', '', '', '', '']); // spacer after transaction
  }

  final totalSales = widget.sales.fold<double>(
    0,
    (sum, item) => sum + _parseAmount(item['tranamt']),
  );

  PrinterHelper2.printReport(
    reportTitle1: 'Vehicle Customer Sales Detail',
    reportTitle2: '',
    reportTitle3: '',
    reportSTitle: reportSTitle,

    headers: headers,
    rows: allRows,
    showTotals: true,
    totalColumnIndexes: [4], // sum only the Amount column
    columnAlignments: [
      pw.Alignment.topLeft,   // Item
      pw.Alignment.topLeft,   // Description
      pw.Alignment.center,    // Qty
      pw.Alignment.topRight,  // Unit Price
      pw.Alignment.topRight,  // Amount
    ],
    columnFormats: ['string', 'string', 'decimal', 'decimal', 'decimal'],
    columnWidths: [60, 400, 100, 100, 100],
    pageFormat: PdfPageFormat.a4,
    defaultFontSize: 8.0,
  );
}

 // pdf
 void _generatePdf(BuildContext context) async {
  const sep = 253;
  final headers = ['Item', 'Description', 'Qty', 'Unit Price', 'Amount'];
 
  final first = widget.sales.isNotEmpty ? widget.sales.first : null;
  final code = first?['trancode'] ?? '';
  final date = first?['trandate'] ?? '';
  final soldCode = first?['transoldcode'] ?? '';
  final soldName = first?['transoldname'] ?? '';
 
  final reportSTitle = [
    'Tran Code: $code',
    'Tran Date: $date',
    'Sold Code: $soldCode',
    'Sold Name: $soldName',
    'Address: $_address',
    'TelNo: $_telno',
  ];

 final allRows = <List<dynamic>>[];
  int itemCounter = 0;   // <-- add this before the for-loop

  for (var sale in widget.sales) {

        double camt = 0;
	final List<String> itemList = [];
	final List<String> descList = [];
	final List<String> qtyList  = [];
	final List<String> uprsList = [];
	final List<String> amtList  = [];

	//ADD VEHICLE PRICE
        itemList.add("001");
	descList.add(sale['brand'] + ' ' + sale['model'] + ' ' + sale['newused'] + ' ' + sale['colour']);
	qtyList.add("1");
	uprsList.add(sale['vehsprice']);
	amtList.add(sale['vehsprice']);
	//ADD VEHICLE DETAIL
        itemList.add("");
	descList.add(sale['vehno'] + ' ' + sale['engno'] + ' ' + sale['chsno']);
	qtyList.add("");
	uprsList.add("");
	amtList.add("");

	//ADD FINANCE TYPE DETAIL
        itemList.add("");
	descList.add(sale['transoldtype'] + ' ' + sale['transoldto']);
	qtyList.add("");
	uprsList.add("");
	amtList.add("");

	//ADD ROADTAX
        camt = double.tryParse(sale['roadtax'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Roadtax - " + sale['roadtaxdesc']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD INSURANCE MOTOR
        camt = double.tryParse(sale['insuran'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Insurance Motor - " + sale['insurandesc'] + ' ' + sale['motorsuminsured']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD INSURANCE PA
        camt = double.tryParse(sale['pa'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Insurance PA- " + sale['pasuminsured']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD JPJ REG FEE
        camt = double.tryParse(sale['regfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("JPJ / Transfer Fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD number plate
        camt = double.tryParse(sale['noplate'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("No Plate " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD accessories
        camt = double.tryParse(sale['accessories'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Accessories " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD Extended Warranty
        camt = double.tryParse(sale['ewarranty'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Extended Warranty " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD commissioner oath
        camt = double.tryParse(sale['coath'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("commissioner oath " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD inspection fee
        camt = double.tryParse(sale['inspectionfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Inspection fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD ownership claim
        camt = double.tryParse(sale['ownership'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Ownership claim " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD stamping fee
        camt = double.tryParse(sale['stampingfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Stamping fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD Handling fee
        camt = double.tryParse(sale['handlingfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Handling fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD discount
        camt = double.tryParse(sale['discount'].toString().replaceAll(',', '')) ?? 0;
        camt += double.tryParse(sale['hpdiscount'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Discount " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}

	//ADD SST/GST
        camt = double.tryParse(sale['sstamt'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("SST " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD rounding
        camt = double.tryParse(sale['rounding'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Cent Rounding " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}

        // add for own-finance and other-finance
	if (sale['transoldtype']?.toString().toUpperCase()  != "CASH") {
         // add total price
         itemList.add("");
  	 descList.add("Total Price " + sale['tranamt']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add downpayment
         itemList.add("");
  	 descList.add("Downpayment " + sale['downpayment']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add loan amt
         itemList.add("");
  	 descList.add("Loan Amount " + sale['loan']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add loan period
         itemList.add("");
  	 descList.add("Period And Rate " + sale['period'] + 'Months' + sale['rate'] + '%'  );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add finance charges 
         itemList.add("");
  	 descList.add("Finance Charges " + sale['finchg']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add balance payable
         itemList.add("");
  	 descList.add("Balance Payable " + sale['balpay']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add repayment month
         itemList.add("");
  	 descList.add("Instalment " + sale['minstno'] + ' X ' + sale['minstamt'] + ' ' +  sale['linstno'] + ' X ' + sale['linstamt'] );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");

	}
    for (int i = 0; i < itemList.length; i++) {
     final qty = double.tryParse(qtyList[i].replaceAll(',', '').trim()) ?? 0;
     final uprs = double.tryParse(uprsList[i].replaceAll(',', '').trim()) ?? 0;
     final amt = double.tryParse(amtList[i].replaceAll(',', '').trim()) ?? 0;
     final displayAmt = amt == 0 ? '' : amt;
	String displayItem;
	if (amt != 0) {
 	 itemCounter++;
  	displayItem = itemCounter.toString();
	} else {
	  displayItem = '';  // blank for amt = 0
	}
	final displayQty  = qty == 0 ? '' : qty;
	final displayUprs = uprs == 0 ? '' : uprs;

	allRows.add([
 	 displayItem,   // Item No
 	 descList[i],   // Description (keep)
 	 displayQty,    // Qty
 	 displayUprs,   // Unit Price
 	 displayAmt,           // Amount (keep or remove?)
	]);

      // Optional multi-line description
      final extraDesc = sale['extradesc']?[i];
      if (extraDesc != null && extraDesc.isNotEmpty) {
        for (var line in extraDesc.split('\n')) {
          allRows.add(['', line, '', '', '']);
        }
      }
    }

    allRows.add(['', '', '', '', '']); // spacer after transaction
  }

  final totalSales = widget.sales.fold<double>(
    0,
    (sum, item) => sum + _parseAmount(item['tranamt']),
  );


   

  final defaultFontSize = 5.0; // Or compute scaling based on table width
  final filePath = await PdfHelper.generateReportPdf(
  fileName: 'Vehicle_Customer_Sales_Detail_Report',
    reportTitle1: 'Vehicle Customer Sales Detail',
    reportTitle2: '',
    reportTitle3: '',
    reportSTitle: reportSTitle,
  headers: headers,
  rows: allRows,
   pageFormat: PdfPageFormat.a4,
  showTotals: true,
  
     totalColumnIndexes: [4], // sum only the Amount column
  columnAlignments: [
    pw.Alignment.topLeft,   // Item
      pw.Alignment.topLeft,   // Description
      pw.Alignment.center,    // Qty
      pw.Alignment.topRight,  // Unit Price
      pw.Alignment.topRight,  // Amount
   ],
    columnFormats: ['string', 'string', 'decimal', 'decimal', 'decimal'],
    columnWidths: [60, 400, 100, 100, 100],
  defaultFontSize: 8.0, // 👈 pass here
 );

  // Optional: show success message
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('PDF saved: $filePath')),
  );
 }


// generate email
void _generateEmail(BuildContext context) async {
  const sep = 253;
  final headers = ['Item', 'Description', 'Qty', 'Unit Price', 'Amount'];
 
  final first = widget.sales.isNotEmpty ? widget.sales.first : null;
  final code = first?['trancode'] ?? '';
  final date = first?['trandate'] ?? '';
  final soldCode = first?['transoldcode'] ?? '';
  final soldName = first?['transoldname'] ?? '';
 
  final reportSTitle = [
    'Tran Code: $code',
    'Tran Date: $date',
    'Sold Code: $soldCode',
    'Sold Name: $soldName',
    'Address: $_address',
    'TelNo: $_telno',
  ];

 final allRows = <List<dynamic>>[];
  int itemCounter = 0;   // <-- add this before the for-loop

  for (var sale in widget.sales) {

        double camt = 0;
	final List<String> itemList = [];
	final List<String> descList = [];
	final List<String> qtyList  = [];
	final List<String> uprsList = [];
	final List<String> amtList  = [];

	//ADD VEHICLE PRICE
        itemList.add("001");
	descList.add(sale['brand'] + ' ' + sale['model'] + ' ' + sale['newused'] + ' ' + sale['colour']);
	qtyList.add("1");
	uprsList.add(sale['vehsprice']);
	amtList.add(sale['vehsprice']);
	//ADD VEHICLE DETAIL
        itemList.add("");
	descList.add(sale['vehno'] + ' ' + sale['engno'] + ' ' + sale['chsno']);
	qtyList.add("");
	uprsList.add("");
	amtList.add("");

	//ADD FINANCE TYPE DETAIL
        itemList.add("");
	descList.add(sale['transoldtype'] + ' ' + sale['transoldto']);
	qtyList.add("");
	uprsList.add("");
	amtList.add("");

	//ADD ROADTAX
        camt = double.tryParse(sale['roadtax'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Roadtax - " + sale['roadtaxdesc']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD INSURANCE MOTOR
        camt = double.tryParse(sale['insuran'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Insurance Motor - " + sale['insurandesc'] + ' ' + sale['motorsuminsured']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD INSURANCE PA
        camt = double.tryParse(sale['pa'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Insurance PA- " + sale['pasuminsured']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD JPJ REG FEE
        camt = double.tryParse(sale['regfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("JPJ / Transfer Fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD number plate
        camt = double.tryParse(sale['noplate'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("No Plate " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD accessories
        camt = double.tryParse(sale['accessories'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Accessories " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD Extended Warranty
        camt = double.tryParse(sale['ewarranty'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Extended Warranty " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD commissioner oath
        camt = double.tryParse(sale['coath'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("commissioner oath " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD inspection fee
        camt = double.tryParse(sale['inspectionfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Inspection fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD ownership claim
        camt = double.tryParse(sale['ownership'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Ownership claim " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD stamping fee
        camt = double.tryParse(sale['stampingfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Stamping fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD Handling fee
        camt = double.tryParse(sale['handlingfee'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Handling fee " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD discount
        camt = double.tryParse(sale['discount'].toString().replaceAll(',', '')) ?? 0;
        camt += double.tryParse(sale['hpdiscount'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Discount " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}

	//ADD SST/GST
        camt = double.tryParse(sale['sstamt'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("SST " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}
	//ADD rounding
        camt = double.tryParse(sale['rounding'].toString().replaceAll(',', '')) ?? 0;
	if (camt != 0) {
         itemList.add("");
  	 descList.add("Cent Rounding " );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add(NumberFormat('#,##0.00').format(camt));
	}

        // add for own-finance and other-finance
	if (sale['transoldtype']?.toString().toUpperCase()  != "CASH") {
         // add total price
         itemList.add("");
  	 descList.add("Total Price " + sale['tranamt']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add downpayment
         itemList.add("");
  	 descList.add("Downpayment " + sale['downpayment']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add loan amt
         itemList.add("");
  	 descList.add("Loan Amount " + sale['loan']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add loan period
         itemList.add("");
  	 descList.add("Period And Rate " + sale['period'] + 'Months' + sale['rate'] + '%'  );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add finance charges 
         itemList.add("");
  	 descList.add("Finance Charges " + sale['finchg']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add balance payable
         itemList.add("");
  	 descList.add("Balance Payable " + sale['balpay']);
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");
         // add repayment month
         itemList.add("");
  	 descList.add("Instalment " + sale['minstno'] + ' X ' + sale['minstamt'] + ' ' +  sale['linstno'] + ' X ' + sale['linstamt'] );
	 qtyList.add("");
	 uprsList.add("");
	 amtList.add("");

	}
    for (int i = 0; i < itemList.length; i++) {
     final qty = double.tryParse(qtyList[i].replaceAll(',', '').trim()) ?? 0;
     final uprs = double.tryParse(uprsList[i].replaceAll(',', '').trim()) ?? 0;
     final amt = double.tryParse(amtList[i].replaceAll(',', '').trim()) ?? 0;
     final displayAmt = amt == 0 ? '' : amt;
	String displayItem;
	if (amt != 0) {
 	 itemCounter++;
  	displayItem = itemCounter.toString();
	} else {
	  displayItem = '';  // blank for amt = 0
	}
	final displayQty  = qty == 0 ? '' : qty;
	final displayUprs = uprs == 0 ? '' : uprs;

	allRows.add([
 	 displayItem,   // Item No
 	 descList[i],   // Description (keep)
 	 displayQty,    // Qty
 	 displayUprs,   // Unit Price
 	 displayAmt,           // Amount (keep or remove?)
	]);

      // Optional multi-line description
      final extraDesc = sale['extradesc']?[i];
      if (extraDesc != null && extraDesc.isNotEmpty) {
        for (var line in extraDesc.split('\n')) {
          allRows.add(['', line, '', '', '']);
        }
      }
    }

    allRows.add(['', '', '', '', '']); // spacer after transaction
  }

  final totalSales = widget.sales.fold<double>(
    0,
    (sum, item) => sum + _parseAmount(item['tranamt']),
  );


   

  final defaultFontSize = 5.0; // Or compute scaling based on table width
  EmailHelper.showEmailDialog(
    context,
    reportTitle: 'Vehicle Customer Sales For - $code',
    sales: widget.sales,
    pdfGenerator: () async {
      // ✅ Use generateReportPdfBytes instead of generateReportPdf
      final pdfBytes = await PdfHelper.generateReportPdfBytes(
        reportTitle1: 'Vehicle Customer Sales For - $code',
        reportTitle2: "",
        reportTitle3: '',
        reportSTitle: reportSTitle,
 
        headers: headers,
        rows: allRows,
        pageFormat: PdfPageFormat.a4,
        showTotals: true,
     totalColumnIndexes: [4], // sum only the Amount column
        columnAlignments: [
       pw.Alignment.topLeft,   // Item
      pw.Alignment.topLeft,   // Description
      pw.Alignment.center,    // Qty
      pw.Alignment.topRight,  // Unit Price
      pw.Alignment.topRight,  // Amount
      
        ],
    columnFormats: ['string', 'string', 'decimal', 'decimal', 'decimal'],
    columnWidths: [60, 400, 100, 100, 100],
  defaultFontSize: 8.0, // 👈 pass here
      );

      return pdfBytes; // ✅ Return Uint8List
    },
  );
}



}
