import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../widgets/standard_appbar.dart';
import '../utils/email_helper.dart';
import 'package:printing/printing.dart';
import '../config_manager.dart';
import '../global_data.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:open_filex/open_filex.dart';
import '../utils/web_download_helper_stub.dart'
    if (dart.library.html) '../utils/web_download_helper_web.dart';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show rootBundle;
import '../utils/printer_helper.dart';
import '../utils/display_program_name.dart';

final ddmmyyyy = DateFormat('dd-MM-yyyy');

class vh_0_balance_enquiry_screen extends StatefulWidget {
  const vh_0_balance_enquiry_screen({Key? key}) : super(key: key);

  @override
  State<vh_0_balance_enquiry_screen> createState() =>
      _vh_0_balance_enquiry_screenState();
}

class _vh_0_balance_enquiry_screenState
    extends State<vh_0_balance_enquiry_screen> {
  final String apiBase = ConfigManager.defaultBaseUrl + "/api/D3VehicleBalEnq";
  final _formKey = GlobalKey<FormState>();

  // controllers
  final _modelnoController = TextEditingController(text: 'ALL');
  final _vehilcletypeController = TextEditingController(text: ' ');
  final _brandnameController = TextEditingController(text: ' ');
  final _modelnameController = TextEditingController(text: ' ');
  final _modelyearController = TextEditingController(text: ' ');
  final _enginecapacityController = TextEditingController(text: ' ');
  final _petroldieselController = TextEditingController(text: ' ');
  final _originController = TextEditingController(text: ' ');
  final _cashpriceController = TextEditingController(text: ' ');
  final _hppriceController = TextEditingController(text: ' ');
  final _downpaymentController = TextEditingController(text: ' ');
  final _loanamountController = TextEditingController(text: ' ');

  DateTime? _dateTo;
  bool _loading = false;
  List<dynamic> _results = [];
  Map<String, double> _monthlyTotals = {};
  Map<String, int> _monthlyInvoices = {};

  int _totalInvoices = 0;
  double _totalSales = 0;

  @override
  void initState() {
    super.initState();
    _dateTo = DateTime.now();
  }

  String encodeParam(String value) => Uri.encodeComponent(value);

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateTo ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dateTo = picked;
      });
    }
  }

  Future<void> _searchData() async {
    if (!_formKey.currentState!.validate()) return;

    if (_dateTo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select date")),
      );
      return;
    }

    setState(() {
      _loading = true;
      _results = [];
      _monthlyTotals = {};
      _monthlyInvoices = {};
      _totalInvoices = 0;
      _totalSales = 0;
    });

    try {
      final dt = DateFormat('dd-MM-yyyy').format(_dateTo!);
      final uri = Uri.parse(
        "$apiBase"
        "?account=${GlobalData.DatabaseName}"
        "&modelno=${encodeParam(_modelnoController.text)}"
        "&asat=$dt",
      );

      final res = await http.get(uri);
      if (res.statusCode != 200) {
        throw Exception("HTTP ${res.statusCode}");
      }

      final data = json.decode(res.body);

      if (data["valid"] == true && data["data"] is List) {
        _results = data["data"];
        _monthlyTotals = {};
        _monthlyInvoices = {};
        _totalInvoices = 0;
        _totalSales = 0;

        for (var sale in _results) {
          final dateStr = sale['trandate'] ?? '';
          if (dateStr.toString().trim().isEmpty) continue;
          var loc = (sale['loc'] ?? '').toString().toUpperCase();
          if (loc == "") loc = "HQ";
          final date = DateFormat('dd-MM-yyyy').parse(dateStr);
          final monthKey = loc;
          String amtStr = sale['inprice']?.toString() ?? '0';
          amtStr = amtStr.replaceAll(',', '').trim();
          final amount = double.tryParse(amtStr) ?? 0;
          _monthlyTotals[monthKey] = (_monthlyTotals[monthKey] ?? 0) + amount;
          _monthlyInvoices[monthKey] = (_monthlyInvoices[monthKey] ?? 0) + 1;
          _totalInvoices++;
          _totalSales += amount;
        }
      } else {
        // no valid data
        _results = [];
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching data: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _modelnoController.dispose();
    _vehilcletypeController.dispose();
    _brandnameController.dispose();
    _modelnameController.dispose();
    _modelyearController.dispose();
    _enginecapacityController.dispose();
    _petroldieselController.dispose();
    _originController.dispose();
    _cashpriceController.dispose();
    _hppriceController.dispose();
    _downpaymentController.dispose();
    _loanamountController.dispose();
    super.dispose();
  }

  // ----------------- UI BUILD -----------------
  @override
  Widget build(BuildContext context) {
    final dtText = _dateTo == null ? '' : DateFormat('dd-MM-yyyy').format(_dateTo!);

    return Scaffold(
      appBar: StandardAppBar(
        title: "Vehicle Balance Enquiry",
        fileName: getCallerFileName().replaceAll('.dart', ''),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 600;

                // Main vertical content (form + result area)
                final mainContent = ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: isMobile ? constraints.maxWidth * 1.0 : constraints.maxWidth,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // FORM (uses SizedBox widths so it is safe)
                          _buildFormSection(dtText),

                          const SizedBox(height: 12),

                          // SEARCH SUMMARY and TABLE (wrapped for horizontal scroll & zoom)
                          _results.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12.0),
                                  child: Text("No records found"),
                                )
                              : _buildScrollableReportArea(isMobile, constraints),
                        ],
                      ),
                    ),
                  ),
                );

                // If mobile, allow pinch/zoom for the entire main content (optional)
                final content = isMobile
                    ? InteractiveViewer(
                        minScale: 0.6,
                        maxScale: 3.0,
                        boundaryMargin: const EdgeInsets.all(50),
                        panEnabled: true,
                        scaleEnabled: true,
                        child: mainContent,
                      )
                    : mainContent;

                return Container(
                  color: Colors.grey[100],
                  child: content,
                );
              },
            ),
    );
  }

  // ----------------- Form Section (SizedBox-based, avoids Expanded) -----------------
  Widget _buildFormSection(String dtText) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Row 1: Model No + Vehicle Type
          Row(
            children: [
              SizedBox(
                width: 220,
                child: TextFormField(
                  controller: _modelnoController,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: "Model No",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () => _searchCodeName(
                        context,
                        _modelnoController,
                        "VEHICLE_MAST",
                        _vehilcletypeController,
                        _brandnameController,
                        _modelnameController,
                        _modelyearController,
                        _enginecapacityController,
                        _petroldieselController,
                        _originController,
                        _cashpriceController,
                        _hppriceController,
                        _downpaymentController,
                        _loanamountController,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 220,
                child: TextFormField(
                  controller: _vehilcletypeController,
                  readOnly: true,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: "Vehicle Type",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Date as at
              SizedBox(
                width: 160,
                child: TextFormField(
                  readOnly: true,
                  controller: TextEditingController(text: dtText),
                  decoration: InputDecoration(
                    labelText: "As at",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () => _pickDate(context),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Row 2: Brand + Model Name
          Row(
            children: [
              SizedBox(
                width: 220,
                child: TextFormField(
                  controller: _brandnameController,
                  readOnly: true,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: "Brand Name",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 300,
                child: TextFormField(
                  controller: _modelnameController,
                  readOnly: true,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: "Model Name",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Row 3: Model Year + Engine Capacity + Petrol/Diesel
          Row(
            children: [
              SizedBox(
                width: 160,
                child: TextFormField(
                  controller: _modelyearController,
                  readOnly: true,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: "Model Year",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 200,
                child: TextFormField(
                  controller: _enginecapacityController,
                  readOnly: true,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: "Engine Capacity",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 160,
                child: TextFormField(
                  controller: _petroldieselController,
                  readOnly: true,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: "Petrol/Diesel",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Row 4: Origin + Cash Price
          Row(
            children: [
              SizedBox(
                width: 180,
                child: TextFormField(
                  controller: _originController,
                  readOnly: true,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: "Origin",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 180,
                child: TextFormField(
                  controller: _cashpriceController,
                  readOnly: true,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: "Cash Price",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 160,
                child: TextFormField(
                  controller: _hppriceController,
                  readOnly: true,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: "HP Price",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Row 5: Down payment + Loan amount + Search button
          Row(
            children: [
              SizedBox(
                width: 180,
                child: TextFormField(
                  controller: _downpaymentController,
                  readOnly: true,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: "Downpayment",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 180,
                child: TextFormField(
                  controller: _loanamountController,
                  readOnly: true,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    labelText: "Loan Amount",
                    labelStyle: TextStyle(color: Colors.blue[900]),
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _searchData,
                icon: const Icon(Icons.search),
                label: const Text("Search"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------- Scrollable Report area (horizontal + vertical) -----------------
  Widget _buildScrollableReportArea(bool isMobile, BoxConstraints constraints) {
    final table = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth:
              isMobile ? constraints.maxWidth * 1.2 : constraints.maxWidth,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: _buildResultTable(), // summary + breakdown + DataTable
        ),
      ),
    );

    return isMobile
        ? InteractiveViewer(
            minScale: 0.5,
            maxScale: 3.0,
            boundaryMargin: const EdgeInsets.all(50),
            child: table,
          )
        : table;
  }

  // ----------------- Result table with totals and breakdown -----------------
  Widget _buildResultTable() {
    // totals
    final totalNew = _results
        .where((r) =>
            (r['newused'] ?? '').toString().toUpperCase() == 'NEW')
        .length;
    final totalUsed = _results
        .where((r) =>
            (r['newused'] ?? '').toString().toUpperCase() == 'SECONDHAND' ||
            (r['newused'] ?? '').toString().toUpperCase() == 'USED')
        .length;

    // breakdown: brand -> model -> newUsed -> colour -> count
    final Map<String, Map<String, Map<String, Map<String, int>>>> breakdown =
        {};

    for (var r in _results) {
      final brand = (r['brand'] ?? '').toString();
      final model = (r['modelname'] ?? '').toString();
      final newUsed = (r['newused'] ?? '').toString().toUpperCase();
      final colour = (r['colour'] ?? '').toString();

      if (brand.isEmpty && model.isEmpty) continue;

      breakdown.putIfAbsent(brand, () => {});
      breakdown[brand]!.putIfAbsent(model, () => {});
      breakdown[brand]![model]!.putIfAbsent(newUsed, () => {});
      breakdown[brand]![model]![newUsed]!.putIfAbsent(colour, () => 0);
      breakdown[brand]![model]![newUsed]![colour] =
          (breakdown[brand]![model]![newUsed]![colour] ?? 0) + 1;
    }

    // Build UI
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // totals
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            "Total New: $totalNew    Total Used: $totalUsed    (Total Rows: ${_results.length})",
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),

        // breakdown
        if (breakdown.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: breakdown.entries.map((brandEntry) {
                final brand = brandEntry.key.isEmpty ? '(Unknown Brand)' : brandEntry.key;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(brand,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      ...brandEntry.value.entries.map((modelEntry) {
                        final model = modelEntry.key.isEmpty ? '(Unknown Model)' : modelEntry.key;
                        return Padding(
                          padding: const EdgeInsets.only(left: 8.0, bottom: 4.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(model,
                                  style: const TextStyle(
                                      fontSize: 11, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              ...modelEntry.value.entries.map((nuEntry) {
                                final nu = nuEntry.key.isEmpty ? '(Unknown)' : nuEntry.key;
                                return Padding(
                                  padding: const EdgeInsets.only(left: 16.0, bottom: 4.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("$nu:",
                                          style: const TextStyle(
                                              fontSize: 10, fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 2),
                                      ...nuEntry.value.entries.map((colorEntry) {
                                        final colour = colorEntry.key.isEmpty ? '(Unknown Color)' : colorEntry.key;
                                        final cnt = colorEntry.value;
                                        return Padding(
                                          padding: const EdgeInsets.only(left: 24.0, bottom: 2.0),
                                          child: Text("$colour : $cnt unit",
                                              style: const TextStyle(fontSize: 10)),
                                        );
                                      }).toList(),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

        const SizedBox(height: 8),

        // DataTable (wrapped horizontally by parent)
        DataTable(
          headingTextStyle:
              const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          dataTextStyle: const TextStyle(fontSize: 12),
          columnSpacing: 12,
          columns: const [
            DataColumn(label: SizedBox(width: 30, child: Text("Item", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
            DataColumn(label: SizedBox(width: 60, child: Text("Model No", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
            DataColumn(label: SizedBox(width: 60, child: Text("Brand", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
            DataColumn(label: SizedBox(width: 120, child: Text("Model Name", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
            DataColumn(label: SizedBox(width: 60, child: Text("Location", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
            DataColumn(label: SizedBox(width: 90, child: Text("New/Used", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
            DataColumn(label: SizedBox(width: 70, child: Text("Colour", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
            DataColumn(label: SizedBox(width: 140, child: Text("Engine No", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
            DataColumn(label: SizedBox(width: 140, child: Text("Chassis No", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
            DataColumn(label: SizedBox(width: 100, child: Text("Vehicle No", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
            DataColumn(label: SizedBox(width: 60, child: Text("Status", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
            DataColumn(label: SizedBox(width: 80, child: Text("In Date", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
            DataColumn(label: SizedBox(width: 90, child: Text("In Price", textAlign: TextAlign.right, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))),
          ],
          rows: _results.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final row = entry.value;
            final modelcode = (row['modelcode'] ?? '').toString();
            final brand = (row['brand'] ?? '').toString();
            final modelname = (row['modelname'] ?? '').toString();
            final loc = (row['loc'] ?? '').toString();
            final newused = (row['newused'] ?? '').toString();
            final colour = (row['colour'] ?? '').toString();
            final engno = (row['engno'] ?? '').toString();
            final chsno = (row['chsno'] ?? '').toString();
            final vehno = (row['vehno'] ?? '').toString();
            final status = (row['status'] ?? '').toString();
            final indate = (row['indate'] ?? '').toString();
            final inprice = (row['inprice'] ?? '').toString();

            String amtText = '';
            final amtVal =
                double.tryParse(inprice.replaceAll(',', '').trim());
            amtText = (amtVal != null)
                ? NumberFormat('#,##0.00').format(amtVal)
                : ' ';

            return DataRow(cells: [
              DataCell(SizedBox(width: 30, child: Text(idx.toString(), style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 60, child: Text(modelcode, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 60, child: Text(brand, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 120, child: Text(modelname, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 60, child: Text(loc, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 90, child: Text(newused, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 70, child: Text(colour, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 140, child: Text(engno, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 140, child: Text(chsno, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 100, child: Text(vehno, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 60, child: Text(status, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 80, child: Text(indate, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 90, child: Align(alignment: Alignment.centerRight, child: Text(amtText, style: const TextStyle(fontSize: 10))))),
            ]);
          }).toList(),
        ),
      ],
    );
  }

  // ----------------- search dialog and fetch code name (unchanged) -----------------
  Future<void> _searchCodeName(
    BuildContext context,
    TextEditingController modelnoController,
    String tableName,
    TextEditingController vehilcletypeController,
    TextEditingController brandnameController,
    TextEditingController modelnameController,
    TextEditingController modelyearController,
    TextEditingController enginecapacityController,
    TextEditingController petroldieselController,
    TextEditingController originController,
    TextEditingController cashpriceController,
    TextEditingController hppriceController,
    TextEditingController downpaymentController,
    TextEditingController loanamountController,
  ) async {
    final codes = await fetchCodeName(modelnoController, tableName);
    if (!context.mounted) return;
    final selected = await showDialog<CodeName>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Search Result ${tableName}",
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: codes.length,
              itemBuilder: (_, i) {
                final p = codes[i];
                return ListTile(
                  title: Text("${p.modelno} - ${p.brandname} - ${p.modelname}",
                      style: const TextStyle(fontSize: 12)),
                  onTap: () => Navigator.pop(context, p),
                );
              },
            ),
          ),
        );
      },
    );
    if (selected != null) {
      setState(() {
        modelnoController.text = selected.modelno;
        vehilcletypeController.text = selected.vehilcletype;
        brandnameController.text = selected.brandname;
        modelnameController.text = selected.modelname;
        modelyearController.text = selected.modelyear;
        enginecapacityController.text = selected.enginecapacity;
        petroldieselController.text = selected.petroldiesel;
        originController.text = selected.origin;
        cashpriceController.text = selected.cashprice;
        hppriceController.text = selected.hpprice;
        downpaymentController.text = selected.downpayment;
        loanamountController.text = selected.loanamount;
      });
    }
  }

  Future<List<CodeName>> fetchCodeName(
      TextEditingController controller, String tableName) async {
    final String apiBase = ConfigManager.defaultBaseUrl + "/api/D3VehicleMast";
    try {
      final uri = Uri.parse(
        "$apiBase"
        "?account=${GlobalData.DatabaseName}"
        "&modelno=${controller.text}",
      );
      final res = await http.get(uri);
      if (res.statusCode != 200) {
        throw Exception("HTTP ${res.statusCode}");
      }
      final data = json.decode(res.body);
      List items = data["items"] ?? [];
      return items.map<CodeName>((item) {
        return CodeName(
          modelno: item["modelno"].toString(),
          vehilcletype: item["vehilcletype"].toString(),
          brandname: item["brandname"].toString(),
          modelname: item["modelname"].toString(),
          modelyear: item["modelyear"].toString(),
          enginecapacity: item["enginecapacity"].toString(),
          petroldiesel: item["petroldiesel"].toString(),
          origin: item["origin"].toString(),
          cashprice: item["cashprice"].toString(),
          hpprice: item["hpprice"].toString(),
          downpayment: item["downpayment"].toString(),
          loanamount: item["loanamount"].toString(),
        );
      }).toList();
    } catch (e) {
      print("Error fetching Code Name: $e");
      return [];
    }
  }
}

class CodeName {
  final String modelno;
  final String vehilcletype;
  final String brandname;
  final String modelname;
  final String modelyear;
  final String enginecapacity;
  final String petroldiesel;
  final String origin;
  final String cashprice;
  final String hpprice;
  final String downpayment;
  final String loanamount;

  CodeName({
    required this.modelno,
    required this.vehilcletype,
    required this.brandname,
    required this.modelname,
    required this.modelyear,
    required this.enginecapacity,
    required this.petroldiesel,
    required this.origin,
    required this.cashprice,
    required this.hpprice,
    required this.downpayment,
    required this.loanamount,
  });
}
