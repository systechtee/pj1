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

final ddmmyyyy = DateFormat('dd-MM-yyyy');

class ots_3_detail_sales_report_screen extends StatefulWidget {
  final String trancode;
  final List<dynamic> sales;

  const ots_3_detail_sales_report_screen({
    Key? key,
    required this.trancode,
    required this.sales,
  }) : super(key: key);

  @override
  State<ots_3_detail_sales_report_screen> createState() => _ots_3_detail_sales_report_screenState();
}

class _ots_3_detail_sales_report_screenState extends State<ots_3_detail_sales_report_screen> {
  final TransformationController _zoomController = TransformationController();

  @override
  void dispose() {
    _zoomController.dispose();
    super.dispose();
  }

  double _parseAmount(dynamic val) {
    return double.tryParse(val?.toString().replaceAll(',', '').trim() ?? '0') ?? 0;
  }

  void _resetZoom() {
    setState(() {
      _zoomController.value = Matrix4.identity();
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalSales =
        widget.sales.fold<double>(0, (sum, item) => sum + _parseAmount(item['tranamt']));

    return Scaffold(
      appBar: StandardAppBar(
        title: "Sales Detail Report",
        fileName: getCallerFileName().replaceAll('.dart', ''),
      ),
      floatingActionButton: FloatingActionButton.small(
        onPressed: _resetZoom,
        tooltip: "Reset Zoom",
        child: const Icon(Icons.zoom_out_map),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;

          return Container(
            color: Colors.grey[100],
            padding: const EdgeInsets.all(8),
            child: Center(
              child: InteractiveViewer(
                transformationController: _zoomController,
                minScale: 0.5,
                maxScale: 3.0,
                boundaryMargin: const EdgeInsets.all(100),
                panEnabled: true,
                scaleEnabled: true,
                clipBehavior: Clip.none,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: isMobile ? constraints.maxWidth * 1.5 : constraints.maxWidth,
                      ),
                      child: _buildReportBody(context, isMobile, totalSales),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReportBody(BuildContext context, bool isMobile, double totalSales) {
    final sales = widget.sales;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text("Other Sales Detail",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
          for (var entry in sales.asMap().entries)
            _buildSaleSection(entry.key, entry.value, isMobile),
          const Divider(thickness: 2, height: 24),
          _buildTotalRow(totalSales),
          const Divider(thickness: 2, height: 48),
        ],
      ),
    );
  }

  Widget _buildSaleSection(int index, dynamic item, bool isMobile) {
    const sep = 253;
    final code = item['trancode'] ?? '';
    final soldCode = item['transoldcode'] ?? '';
    final soldName = item['transoldname'] ?? '';
    final date = item['trandate'] ?? '';

    final itemList = item['itemraw']?.toString().split(String.fromCharCode(sep)) ?? [];
    final descList = item['descraw']?.toString().split(String.fromCharCode(sep)) ?? [];
    final qtyList = item['qtyraw']?.toString().split(String.fromCharCode(sep)) ?? [];
    final uprsList = item['uprsraw']?.toString().split(String.fromCharCode(sep)) ?? [];
    final amtList = item['amtraw']?.toString().split(String.fromCharCode(sep)) ?? [];

    int count = 0;
    final itemNo = amtList.map((amt) {
      final num = double.tryParse(amt.replaceAll(',', '').trim());
      return (num != null && num > 0) ? (++count).toString() : ' ';
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeaderSection(code, soldCode, soldName, date, isMobile, index),
        _buildTableHeader(),
        ...List.generate(itemList.length,
            (i) => _buildItemRow(i, descList, qtyList, uprsList, amtList, itemNo)),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildHeaderSection(
      String code, String soldCode, String soldName, String date, bool isMobile, int index) {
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
        ],
      ),
    );
  }

  Widget _headerRow(String label, String value, bool isMobile) {
    return SizedBox(
      width: isMobile ? 600 : 800,
      child: Row(
        children: [
          SizedBox(width: 150, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildTableHeader() => Container(
        color: Colors.grey[300],
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: const Row(
          children: [
            SizedBox(width: 100, child: Text("Item", style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 480, child: Text("Description", style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 150, child: Text("Quantity",
                textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 150, child: Text("Unit Price",
                textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(width: 150, child: Text("Amount",
                textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold))),
          ],
        ),
      );

  Widget _buildItemRow(int i, List<String> descList, List<String> qtyList, List<String> uprsList,
      List<String> amtList, List<String> itemNo) {
    String amtText = '';
    if (i < amtList.length) {
      final amtVal = double.tryParse(amtList[i].replaceAll(',', '').trim());
      amtText = (amtVal != null) ? NumberFormat('#,##0.00').format(amtVal) : ' ';
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: i.isEven ? Colors.white : Colors.grey[50],
        border: const Border(bottom: BorderSide(color: Colors.grey, width: 0.3)),
      ),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(itemNo[i])),
          SizedBox(width: 480, child: Text(i < descList.length ? descList[i] : '')),
          SizedBox(width: 150, child: Text(i < qtyList.length ? qtyList[i] : '', textAlign: TextAlign.center)),
          SizedBox(width: 150, child: Text(i < uprsList.length ? uprsList[i] : '', textAlign: TextAlign.right)),
          SizedBox(width: 150, child: Text(amtText, textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  Widget _buildTotalRow(double totalSales) => Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        color: Colors.blue[50],
        child: Row(
          children: [
            const SizedBox(width: 730),
            const SizedBox(
                width: 150,
                child: Text("Total",
                    textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(
              width: 150,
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
