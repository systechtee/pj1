import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import '../utils/printer_helper.dart';
import '../utils/pdf_helper.dart';
import '../widgets/report_action_buttons.dart';
import '../utils/email_helper.dart';
import '../config_manager.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import '../utils/web_download_helper_stub.dart'
    if (dart.library.html) '../utils/web_download_helper_web.dart';
import '../global_data.dart';
import '../widgets/standard_appbar.dart';
import '../utils/display_program_name.dart';
import '../utils/customer_info_service.dart';

final ddmmyyyy = DateFormat('dd-MM-yyyy');
String TelNo = "";
class ots_3_detail_sales_report_screen extends StatefulWidget {
  final String trancode;
  final List<dynamic> sales;

  const ots_3_detail_sales_report_screen({
    Key? key,
    required this.trancode,
    required this.sales,
  }) : super(key: key);

  @override
  State<ots_3_detail_sales_report_screen> createState() =>
      _ots_3_detail_sales_report_screenState();
}

// "http://systech.my:5129/api/CustInfo?account=mms-systech&custtype=insurance&custCode=$custCode");

class _ots_3_detail_sales_report_screenState
    extends State<ots_3_detail_sales_report_screen> {
  Map<String, String> customerAddresses = {}; // cache addresses by custCode

  /// 🧠 Fetch customer info from API and return address
  Future<String> GetCustInfo(String custCode, String soldTo) async {
    if (custCode.isEmpty) return '';

    // return from cache if already fetched
    if (customerAddresses.containsKey(custCode)) {
      return customerAddresses[custCode]!;
    }
    final String apiBase = ConfigManager.defaultBaseUrl + "/api/CustInfo";
    final url = Uri.parse(
        "$apiBase"
        "?account=${GlobalData.DatabaseName}"
        "&custtype=${soldTo}"
        "&custCode=${custCode}",

      );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['valid'] == true) {
          // Combine address fields nicely
          final addr = data['address'] ?? '';

          final TelNoCombine = [
            data['telno'],
            data['faxno'],
            data['hpno'],
            data['email']
          ]
              .where((e) => e != null && e.toString().trim().isNotEmpty)
              .join(', ');

          TelNo = TelNoCombine;

          customerAddresses[custCode] = addr;
          return addr;
        }
      }
    } catch (e) {
      debugPrint("Error fetching address for $custCode: $e");
    }

    return '';
  }

  double _parseAmount(dynamic val) {
    return double.tryParse(val?.toString().replaceAll(',', '').trim() ?? '0') ??
        0;
  }

  @override
  Widget build(BuildContext context) {
    final totalSales = widget.sales
        .fold<double>(0, (sum, item) => sum + _parseAmount(item['tranamt']));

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
                minWidth:
                    isMobile ? constraints.maxWidth * 1.2 : constraints.maxWidth,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: _buildReportBody(context, isMobile, totalSales),
              ),
            ),
          );

          // ✅ Enable zoom only for mobile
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

  Widget _buildReportBody(
      BuildContext context, bool isMobile, double totalSales) {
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
          const Center(
            child: Text(
              "Other Sales Detail",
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
    final soldTo = item['transoldto'] ?? '';
    final soldCode = item['transoldcode'] ?? '';
    final soldName = item['transoldname'] ?? '';
    final date = item['trandate'] ?? '';

    final itemList = _split(item['itemraw'], sep);
    final descList = _split(item['descraw'], sep);
    final qtyList = _split(item['qtyraw'], sep);
    final uprsList = _split(item['uprsraw'], sep);
    final amtList = _split(item['amtraw'], sep);

    int count = 0;
    final itemNo = amtList.map((amt) {
      final num = double.tryParse(amt.replaceAll(',', '').trim());
      return (num != null && num > 0) ? (++count).toString() : ' ';
    }).toList();

    // Async builder to show address
    return FutureBuilder<String>(
      future: GetCustInfo(soldCode,soldTo),
      builder: (context, snapshot) {
        final address = snapshot.data ?? '';
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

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
              TelNo,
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

  List<String> _split(dynamic raw, int sep) =>
      raw?.toString().split(String.fromCharCode(sep)) ?? [];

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
          SizedBox(
              width: itemWidth,
              child: const Text("Item",
                  style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(
              width: descWidth,
              child: const Text("Description",
                  style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(
              width: qtyWidth,
              child: const Text("Quantity",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(
              width: priceWidth,
              child: const Text("Unit Price",
                  textAlign: TextAlign.right,
                  style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(
              width: amtWidth,
              child: const Text("Amount",
                  textAlign: TextAlign.right,
                  style: TextStyle(fontWeight: FontWeight.bold))),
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
          SizedBox(
              width: descWidth,
              child: Text(i < descList.length ? descList[i] : '')),
          SizedBox(
              width: qtyWidth,
              child: Text(i < qtyList.length ? qtyList[i] : '',
                  textAlign: TextAlign.center)),
          SizedBox(
              width: priceWidth,
              child: Text(i < uprsList.length ? uprsList[i] : '',
                  textAlign: TextAlign.right)),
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
}
