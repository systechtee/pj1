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
import 'vds_1_yearly_sales_report_screen.dart';
import 'vds_2_monthly_sales_report_screen.dart';
import 'vds_3_detail_sales_report_screen.dart';

final ddmmyyyy = DateFormat('dd-MM-yyyy'); // Example: 08 Nov

void main() {
  runApp(const MaterialApp(home: vds_0_sales_enquiry_screen()));
}

class vds_0_sales_enquiry_screen extends StatefulWidget {
  const vds_0_sales_enquiry_screen({Key? key}) : super(key: key);

  @override
  State<vds_0_sales_enquiry_screen> createState() =>
      _vds_0_sales_enquiry_screenState();
}

class _vds_0_sales_enquiry_screenState
    extends State<vds_0_sales_enquiry_screen> {
  final String apiBase =
      ConfigManager.defaultBaseUrl + "/api/D3VhDinvoiceMastSalesEnq";
  final _formKey = GlobalKey<FormState>();
  final _salesNoFromController = TextEditingController(text: '0');
  final _salesNoToController = TextEditingController(text: 'ZZZZZZZZZZ');

  DateTime? _dateFrom;
  DateTime? _dateTo;

  String _soldTo = "ALL";
  String _soldCode = "ALL";
  List<String> _soldToList = ["ALL"];

  bool _loading = false;
  List<dynamic> _results = [];
  Map<String, double> _monthlyTotals = {};
  Map<String, int> _monthlyInvoices = {};
  Map<String, Map<String, int>> _newused = {};

  Map<String, int> _tnewused = {"NEW": 0, "SECONDHAND": 0}; // totals for NEW/USED
  Map<String, Map<String, int>> _dealer = {};
  Map<String, int> _tdealer = {}; // <-- Changed to Map<String,int> for global totals
  Map<String, Map<String, int>> _model = {};
  Map<String, int> _tmodel = {}; // <-- Changed to Map<String,int> for global totals

  Map<String, int> _modelgroup = {};
  final Map<String, Map<String, int>> modelgroupnewused = {};

  int _totalInvoices = 0;
  double _totalSales = 0;
  int _totalnew = 0;
  int _totalused = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateFrom = DateTime(now.year, 1, 1);
    _dateTo = DateTime(now.year, 12, 31);
  }

  Future<void> _loadSoldToList() async {
    setState(() {
      _soldToList = ["Loading..."];
      _soldCode = "Loading...";
    });
    try {
      final uri = Uri.parse(
        "${ConfigManager.defaultBaseUrl}/api/Soldtocode"
        "?account=${GlobalData.DatabaseName}"
        "&soldto=$_soldTo",
      );
      final res = await http.get(uri);
      final data = json.decode(res.body);
      if (data["valid"] == true) {
        List<dynamic> list = data["data"] ?? [];
        setState(() {
          _soldToList = ["ALL"];
          for (var row in list) {
            _soldToList.add(row["soldcode"]);
          }
          _soldCode = "ALL";
        });
      } else {
        setState(() {
          _soldToList = ["ALL"];
          _soldCode = "ALL";
        });
      }
    } catch (e) {
      setState(() {
        _soldToList = ["ALL"];
        _soldCode = "ALL";
      });
    }
  }

  Future<void> _pickDate(BuildContext context, bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? (_dateFrom ?? DateTime.now()) : (_dateTo ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _dateFrom = picked;
        } else {
          _dateTo = picked;
        }
      });
    }
  }

  List<String> _split(dynamic raw, int sep) {
    final s = String.fromCharCode(sep);
    return raw?.toString().split(s) ?? [];
  }

  Future<void> _searchData() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dateFrom == null || _dateTo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select both date from and date to")),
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
      _totalnew = 0;
      _totalused = 0;
      _newused = {};
      _tnewused = {"NEW": 0, "SECONDHAND": 0};
      _dealer = {};
      _tdealer = {}; // reset the class-level totals map (do NOT shadow it)
      _model = {};
      _tmodel = {}; // reset the class-level totals map (do NOT shadow it)
      _modelgroup = {}; // reset the class-level totals map (do NOT shadow it)
    });

    try {
      final df = DateFormat('dd-MM-yyyy').format(_dateFrom!);
      final dt = DateFormat('dd-MM-yyyy').format(_dateTo!);

      final uri = Uri.parse(
        "$apiBase"
        "?account=${GlobalData.DatabaseName}"
        "&codefrom=${_salesNoFromController.text}"
        "&codeto=${_salesNoToController.text}"
        "&datefrom=$df"
        "&dateto=$dt"
        "&soldto=$_soldTo"
        "&soldcode=$_soldCode",
      );

      final res = await http.get(uri);
      final data = json.decode(res.body);

      if (data["valid"] == true && data["data"] is List) {
        _results = data["data"];
        const sep = 253;

        for (var sale in _results) {
          String dealercode = sale['transoldname']?.toString() ?? '';
          if (dealercode == '') {
            dealercode = sale['transoldcode']?.toString() ?? '';
          }
          final dateStr = sale['trandate'] ?? '';
          if (dateStr.isEmpty) continue;

          final date = DateFormat('dd-MM-yyyy').parse(dateStr);
          final monthKey = DateFormat('yyyy-MM').format(date);

          String amtStr = sale['nettamt']?.toString() ?? '0';
          amtStr = amtStr.replaceAll(',', '').trim();
          final amount = double.tryParse(amtStr) ?? 0;

          _monthlyTotals[monthKey] = (_monthlyTotals[monthKey] ?? 0) + amount;
          _monthlyInvoices[monthKey] = (_monthlyInvoices[monthKey] ?? 0) + 1;
          _totalInvoices++;
          _totalSales += amount;

          _newused[monthKey] ??= {"NEW": 0, "SECONDHAND": 0};
          final newusedList = _split(sale['newusedraw'], sep);
          _dealer[monthKey] ??= {};
          for (final v in newusedList) {
            if (v == "NEW") {
              _newused[monthKey]!["NEW"] = _newused[monthKey]!["NEW"]! + 1;
              _tnewused["NEW"] = _tnewused["NEW"]! + 1;
              _totalnew++;
              _dealer[monthKey]![dealercode + '-NEW'] =
                  (_dealer[monthKey]![dealercode + '-NEW'] ?? 0) + 1;
              _tdealer[dealercode + '-NEW'] =
                  (_tdealer[dealercode + '-NEW'] ?? 0) + 1;
            }
            if (v == "SECONDHAND") {
              _newused[monthKey]!["SECONDHAND"] =
                  _newused[monthKey]!["SECONDHAND"]! + 1;
              _tnewused["SECONDHAND"] = _tnewused["SECONDHAND"]! + 1;
              _totalused++;
              _dealer[monthKey]![dealercode + '-USED'] =
                  (_dealer[monthKey]![dealercode + '-USED'] ?? 0) + 1;
              // increment global totals map (class-level _tdealer)
              _tdealer[dealercode + '-USED'] =
                  (_tdealer[dealercode + '-USED'] ?? 0) + 1;
            }
          }

          final modelList = _split(sale['modelnameraw'], sep);
          _model[monthKey] ??= {};
          for (final v in modelList) {
              _model[monthKey]![v] =
                  (_model[monthKey]![v] ?? 0) + 1;
              _tmodel[v] =
                  (_tmodel[v] ?? 0) + 1;
          }


        }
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
    _salesNoFromController.dispose();
    _salesNoToController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dfText = _dateFrom == null ? '' : ddmmyyyy.format(_dateFrom!);
    final dtText = _dateTo == null ? '' : ddmmyyyy.format(_dateTo!);

    return Scaffold(
      appBar: StandardAppBar(
        title: "Vehicle Dealer Sales Enquiry",
        fileName: getCallerFileName().replaceAll('.dart', ''),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Sales No From/To
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _salesNoFromController,
                              decoration: const InputDecoration(
                                labelText: "Sales No From",
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _salesNoToController,
                              decoration: const InputDecoration(
                                labelText: "Sales No To",
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Date From/To
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickDate(context, true),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: "Date From",
                                  border: OutlineInputBorder(),
                                ),
                                child: Text(dfText.isEmpty ? "Select" : dfText),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickDate(context, false),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: "Date To",
                                  border: OutlineInputBorder(),
                                ),
                                child: Text(dtText.isEmpty ? "Select" : dtText),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // SoldTo and Code
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _soldTo,
                              decoration: const InputDecoration(
                                labelText: "Sold To",
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(value: "ALL", child: Text("ALL",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(
                                    value: "CREDITOR", child: Text("CREDITOR",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "DEALER", child: Text("DEALER",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(
                                    value: "FINANCIER", child: Text("FINANCIER",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(
                                    value: "INSURANCE", child: Text("INSURANCE",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "BRANCH", child: Text("BRANCH",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                              ],
                              onChanged: (v) async {
                                setState(() => _soldTo = v ?? "ALL");
                                setState(() {
                                  _soldToList = ["ALL"];
                                  _soldCode = "ALL";
                                });
                                if (_soldTo.toUpperCase() != "ALL") {
                                  await _loadSoldToList();
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _soldCode,
                              decoration: const InputDecoration(
                                labelText: "Code",
                                border: OutlineInputBorder(),
                              ),
                              items: _soldToList
                                  .map((e) => DropdownMenuItem(value: e, child: Text(e,style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))))
                                  .toList(),
                              onChanged: (v) => setState(() => _soldCode = v ?? "ALL"),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Buttons
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _searchData,
                            icon: const Icon(Icons.search),
                            label: const Text("Search"),
                          ),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.list_alt),
                            label: const Text("Print"),
                            onPressed: _results.isEmpty
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            vds_1_yearly_sales_report_screen(
                                          monthlyTotals: _monthlyTotals,
                                          monthlyInvoices: _monthlyInvoices,
                                          totalInvoices: _totalInvoices,
                                          totalSales: _totalSales,
                                          newused: _newused,
                                          dealer: _dealer,
                                          tnewused: _tnewused,
                                          tdealer: _tdealer,
                                          year: _dateFrom?.year ?? DateTime.now().year,
                                          datefrom: _dateFrom,
                                          dateto: _dateTo,
                                          totalnew: _totalnew,
                                          totalused: _totalused,
                                          model: _model,
                                          tmodel: _tmodel,
                                        ),
                                      ),
                                    );
                                  },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Results
                if (_results.isEmpty)
                  const Center(child: Text("No records found"))
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text("Sales From ${_dateFrom == null ? '' : ddmmyyyy.format(_dateFrom!)} "
  "to ${_dateTo == null ? '' : ddmmyyyy.format(_dateTo!)}", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),


                      const SizedBox(height: 8),
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: _monthlyTotals.keys.length + 1,
                        itemBuilder: (context, index) {
                          if (index < _monthlyTotals.keys.length) {
                            final monthKey = _monthlyTotals.keys.elementAt(index);
                            final total = _monthlyTotals[monthKey]!;
                            final invoices = _monthlyInvoices[monthKey] ?? 0;
                            final displayMonth = DateFormat('MMM yyyy')
                                .format(DateFormat('yyyy-MM').parse(monthKey));
                            final newCount = _newused[monthKey]?["NEW"] ?? 0;
                            final usedCount =
                                _newused[monthKey]?["SECONDHAND"] ?? 0;

                            return Card(
                              child: ListTile(
                                title: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("$displayMonth [ $invoices bill]",
                                        style: const TextStyle(fontSize: 12,
                                            fontWeight: FontWeight.bold)),
                                    Expanded(
                                      child: Text(
                                        NumberFormat('#,##0.00').format(total),
                                        style: const TextStyle(fontSize: 12,
                                            fontWeight: FontWeight.bold),
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("NEW: $newCount   USED: $usedCount",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,)),
                                    if (_dealer[monthKey] != null &&
                                        _dealer[monthKey]!.isNotEmpty)
                                    Text("Dealer Summary",style: const TextStyle(fontSize: 12,
                                            fontWeight: FontWeight.bold),),
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: _dealer[monthKey]!.entries
                                              .map((entry) {
                                            final dealerName = entry.key;
                                            final dealerCount = entry.value;
                                            return Text("$dealerName: $dealerCount",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,));
                                          }).toList(),
                                        ),
                                      ),
                                   if (_model[monthKey] != null &&
                                        _model[monthKey]!.isNotEmpty)
                                    Text("Model Summary",style: const TextStyle(fontSize: 12,
                                            fontWeight: FontWeight.bold),),
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: _model[monthKey]!.entries
                                              .map((entry) {
                                            final modelName = entry.key;
                                            final modelCount = entry.value;
                                            return Text("$modelName: $modelCount",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,));
                                          }).toList(),
                                        ),
                                      ),

                                  ],
                                ),
                                onTap: () {
                                  final monthSales = _results.where((e) {
                                    final date =
                                        DateFormat('dd-MM-yyyy').parse(e['trandate']);
                                    return DateFormat('yyyy-MM').format(date) ==
                                        monthKey;

                                  }).toList();

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DisplaySalesMonthScreen(
                                        monthKey: monthKey,
                                        sales: monthSales,
					modelgroup: _modelgroup,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          } else {
                            return Card(
                              color: Colors.blue[50],
                              child: ListTile(
                                title: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Yearly Total [ $_totalInvoices bill ]",
                                      style: const TextStyle(fontSize: 12,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Expanded(
                                      child: Text(
                                        NumberFormat('#,##0.00').format(_totalSales),
                                        style: const TextStyle(fontSize: 12,
                                            fontWeight: FontWeight.bold),
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("NEW: $_totalnew   USED: $_totalused",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,)),
                                    if (_tdealer.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: _tdealer.entries.map((entry) {
                                            return Text("${entry.key}: ${entry.value}",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,));
                                          }).toList(),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
              ],
            ),
    );
  }
}

// DisplaySalesMonthScreen and DisplaySalesDetailScreen remain unchanged

class DisplaySalesMonthScreen extends StatelessWidget {
  final String monthKey;
  final List<dynamic> sales;
  final Map<String, int> modelgroup;

  const DisplaySalesMonthScreen(
      {Key? key, required this.monthKey, required this.sales, required this.modelgroup, })
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final displayMonth =
        DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    return Scaffold(
      appBar: StandardAppBar(
        title: "Vehicle Dealer Sales For - $displayMonth",
        fileName: getCallerFileName().replaceAll('.dart', ''),
      ),
      body: Column(
        children: [
          Wrap(
            spacing: 8, // horizontal spacing between buttons
            runSpacing: 8, // vertical spacing when wrapped
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.list_alt),
                label: const Text("Print"),
                onPressed: sales.isEmpty
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => vds_2_monthly_sales_report_screen(
                              monthKey: monthKey,
                              sales: sales,

                            ),
                          ),
                        );
                      },
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "  Vehicle Dealer Sales [$monthKey]",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: sales.length,
              itemBuilder: (context, index) {
                final item = sales[index];
                final amount = double.tryParse(
                        item['nettamt']?.toString().replaceAll(',', '').trim() ?? "0") ?? 0;
                const sep = 253;

                final newusedList = _split(item['newusedraw'], sep);
  		 int newcount = 0;
  		 int usedcount = 0;
                for (int i = 0; i < newusedList.length; i++) {
                 if (newusedList[i]?.toString().toUpperCase() == "NEW"){
                  newcount++;
                 } else {
                  usedcount++;
                 }
                }
                String newuseddesc = "";
                if (newcount != 0) {
                 newuseddesc = "New = $newcount";
                }
                if (usedcount != 0) {
                 if (newuseddesc == ''){
                  newuseddesc = "Used = $usedcount"; 
                 } else {
                  newuseddesc = "$newuseddesc  $usedcount";
                 }
                }
                var soldname = item['transoldname'];
                if (item['transoldname'] == ""){
                  soldname = item['transoldcode'];
                }

                final modelList = _split(item['modelnameraw'], sep);
      		final Map<String, Map<String, int>> modelgroupnewused = {};
		modelgroupnewused.clear();

		for (int i = 0; i < modelList.length; i++) {
 		 final model = modelList[i] ?? "";
 		 final newUsed = (newusedList[i] ?? "").toString().toUpperCase();
                 modelgroupnewused[model] ??= {};  // empty map for this model
   		 modelgroupnewused[model]![newusedList[i]] =
      		 (modelgroupnewused[model]![newusedList[i]] ?? 0) + 1;
		}




                return Card(
                  child: ListTile(
                    title: Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                         Text(item['trancode'] ?? '',
                          style: const TextStyle(fontSize: 12,fontWeight: FontWeight.bold),),
                          Expanded(child: Text(NumberFormat('#,##0.00').format(amount),
                          style: const TextStyle(fontSize: 12,fontWeight:FontWeight.bold),textAlign:TextAlign.right,),),
                             ],
                           ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item['trandate'] ?? '',style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,),),
                        Text(soldname,style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,),),
                        //Text(newuseddesc,style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,),),


                                   if (modelgroupnewused != null &&
                                        modelgroupnewused!.isNotEmpty)
                                    Text("Model Summary",style: const TextStyle(fontSize: 12,
                                            fontWeight: FontWeight.bold),),
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: modelgroupnewused!.entries
                                              .map((entry) {
                                            final modelName = entry.key;
                                            final modelCount = entry.value;
                                            return Text("$modelName: $modelCount",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,));
                                          }).toList(),
                                        ),
                                      ),




                      ],
                    ),
 
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => vds_3_detail_sales_report_screen(
                            trancode: item['trancode']?.toString() ?? '',
                            sales: [item], // you can pass a list of multiple sales if available
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

 List<String> _split(dynamic raw, int sep) {
  final s = String.fromCharCode(sep);   // convert int -> separator string
  return raw?.toString().split(s) ?? [];
 }
}


