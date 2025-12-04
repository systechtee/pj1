import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../widgets/standard_appbar.dart';
import '../utils/email_helper.dart'; // must exist send email_helper
import 'package:printing/printing.dart';
import '../config_manager.dart';
import '../global_data.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb; // ✅ Added for platform check
import 'package:open_filex/open_filex.dart';
import '../utils/web_download_helper_stub.dart'
    if (dart.library.html) '../utils/web_download_helper_web.dart';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show rootBundle;
import '../utils/printer_helper.dart';
import '../utils/display_program_name.dart';

final ddmmyyyy = DateFormat('dd-MM-yyyy'); // Example: 08 Nov

void main() {
  runApp(const MaterialApp(home: vh_0_balance_enquiry_screen()));
}

class vh_0_balance_enquiry_screen extends StatefulWidget {
  const vh_0_balance_enquiry_screen({Key? key}) : super(key: key);

  @override
  State<vh_0_balance_enquiry_screen> createState() => _vh_0_balance_enquiry_screenState();
}

class _vh_0_balance_enquiry_screenState extends State<vh_0_balance_enquiry_screen> {
  final String apiBase = ConfigManager.defaultBaseUrl + "/api/D3VehicleBalEnq";
  final _formKey = GlobalKey<FormState>();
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
  String tablename = "VEHICLE_MAST";

  String encodeParam(String value) {
   return Uri.encodeComponent(value);
  }
  @override
  void initState() {
    super.initState();
    _dateTo = DateTime.now();
  }

 Future<void> _pickDate(BuildContext context, bool isFrom) async {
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
        const SnackBar(content: Text("Please select both date as at")),
      );
      return;
    }
   //print (_modelnoController.text);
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
        "&modelno=${encodeParam(_modelnoController.text)}",

      );
      ///print (uri);
      final res = await http.get(uri);
      final data = json.decode(res.body);

      if (data["valid"] == true && data["data"] is List) {
        _results = data["data"];
        _monthlyTotals = {};
        _monthlyInvoices = {};
         _totalInvoices = 0;
        _totalSales = 0;

        for (var sale in _results) {
          final dateStr = sale['trandate'] ?? '';
          if (dateStr.isEmpty) continue;
	  var loc = (sale['loc'] ?? '').toString().toUpperCase();
          if (loc==""){loc="HQ";}
          final date = DateFormat('dd-MM-yyyy').parse(dateStr);
          final monthKey = loc.toString().toUpperCase();
          String amtStr = sale['inprice']?.toString() ?? '0';
          amtStr = amtStr.replaceAll(',', '').trim();
          final amount = double.tryParse(amtStr) ?? 0;
          _monthlyTotals[loc] = (_monthlyTotals[loc] ?? 0) + amount;
          _monthlyInvoices[loc] = (_monthlyInvoices[loc] ?? 0) + 1;
          _totalInvoices++;
          _totalSales += amount;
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

  @override
  Widget build(BuildContext context) {
    final dtText = _dateTo == null ? '' : DateFormat('dd-MM-yyyy').format(_dateTo!);
    return Scaffold(
      appBar: StandardAppBar(title: "Vehicle Balance Enquiry", 
                                   fileName: getCallerFileName().replaceAll('.dart', ''),),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Row(
                        children: [
			Expanded(
			 child: TextFormField(
			  controller: _modelnoController,
   			  style: const TextStyle(fontSize: 12),
 			  decoration: InputDecoration(
   			  labelText: "Model No",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
    			  suffixIcon: IconButton(
     			   icon: const Icon(Icons.search),
     			   onPressed: () => _searchCodeName			    				(context,_modelnoController,"VEHICLE_MAST",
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
			Expanded(
			 child: TextFormField(
			  controller: _vehilcletypeController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Vehicle Type",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
                        ],
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
			Expanded(
			 child: TextFormField(
			  controller: _brandnameController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Brand Name",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
			const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _modelnameController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Model Name",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
			Expanded(
			 child: TextFormField(
			  controller: _modelyearController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Model Year",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
			const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _enginecapacityController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Engine Capacity",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
                        ],
                      ),
                      const SizedBox(height: 8),
                       Row(
                        children: [
			Expanded(
			 child: TextFormField(
			  controller: _petroldieselController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Petrol/Diesel",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
			const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _originController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Origin",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
                        ],
                      ),
                      const SizedBox(height: 8),
                       Row(
                        children: [
			Expanded(
			 child: TextFormField(
			  controller: _cashpriceController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Cash Price",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
			const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _hppriceController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "HP Price",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
                        ],
                      ),
                      const SizedBox(height: 8),
                       Row(
                        children: [
			Expanded(
			 child: TextFormField(
			  controller: _downpaymentController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Downpayment",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
			const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _loanamountController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Loan Amount",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                         spacing: 8, // horizontal spacing between buttons
 			 runSpacing: 8, // vertical spacing when wrapped
 			 alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _searchData,
                            icon: const Icon(Icons.search),
                            label: const Text("Search"),
                          ),
		        ],
                      ),

                    ],
                  ),
                ),
                //const SizedBox(height: 10),


		if (_results.isEmpty)
		  const Center(child: Text("No records found"))
		else
 		 LayoutBuilder(
  		  builder: (context, constraints) {
     		  final isMobile = constraints.maxWidth < 600;

    		  final table = SingleChildScrollView(
    		    scrollDirection: Axis.horizontal,
      		    child: ConstrainedBox(
        	    constraints: BoxConstraints(
        	    minWidth:
              	    isMobile ? constraints.maxWidth * 1.2 : constraints.maxWidth,
         	   ),
        	  child: SingleChildScrollView(
          	  scrollDirection: Axis.vertical,
          	  child: _buildResultTable(), // your table widget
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
              },
             ),


              ],
            ),
    );
  }

Widget _buildResultTable() {
  // Count total units for New and Used
  int totalNew = _results.where((row) => (row['newused'] ?? '').toString().toUpperCase() == 'NEW').length;
  int totalUsed = _results.where((row) => (row['newused'] ?? '').toString().toUpperCase() == 'SECONDHAND').length;

Map<String, int> brandNewusedCounts = {};
for (var row in _results) {
  String brand = (row['brand'] ?? '').toString().toUpperCase().trim();
  String newused = (row['newused'] ?? '').toString().toUpperCase().trim();
  String key = "$brand - $newused";
  if (key.trim() == "-" || key.trim().isEmpty) {
    key = "UNKNOWN";
  }
  if (!brandNewusedCounts.containsKey(key)) {
    brandNewusedCounts[key] = 1;
  } else {
    brandNewusedCounts[key] = brandNewusedCounts[key]! + 1;
  }
}

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Show total quantity first
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
  	child: Text(
          "Total New: $totalNew    Total Used: $totalUsed",
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ),
     // Loop through each grouped key
    ...brandNewusedCounts.entries.map((e) {
      return Text(
        "${e.key}: ${e.value} units",
        style: const TextStyle(fontSize: 11),
      );
    }).toList(),

      // The DataTable itself
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingTextStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          dataTextStyle: const TextStyle(fontSize: 12),
          columns: const [
            DataColumn(label: Text("Item", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("Model No", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("Brand", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("Model Name", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("Location", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("New/Used", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("Colour", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("Engine No", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("Chassiss No", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("Vehicle No", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("Status", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("In Date", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("In Price", textAlign: TextAlign.right, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
          ],
          rows: _results.asMap().entries.map((entry) {
            final item = entry.key + 1;  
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
            final amtVal = double.tryParse(inprice.replaceAll(',', '').trim());
            amtText = (amtVal != null)
                ? NumberFormat('#,##0.00').format(amtVal)
                : ' ';

            return DataRow(cells: [
              DataCell(SizedBox(width: 30, child: Text(item.toString(), style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 60, child: Text(modelcode, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 60, child: Text(brand, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 100, child: Text(modelname, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 60, child: Text(loc, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 100, child: Text(newused, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 60, child: Text(colour, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 130, child: Text(engno, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 130, child: Text(chsno, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 100, child: Text(vehno, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 60, child: Text(status, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 70, child: Text(indate, style: const TextStyle(fontSize: 10)))),
              DataCell(SizedBox(width: 80, child: Text(amtText, textAlign: TextAlign.right, style: const TextStyle(fontSize: 10)))),
            ]);
          }).toList(),
        ),
      ),
    ],
  );
}


Future<void> _searchCodeName(BuildContext context,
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

) 
  async {
  final codes = await fetchCodeName(modelnoController,tableName,);
  if (!context.mounted) return;
  final selected = await showDialog<CodeName>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text("Search Result ${tableName}",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.bold),),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: codes.length,
            itemBuilder: (_, i) {
              final p = codes[i];
              return ListTile(
                title: Text("${p.modelno} - ${p.brandname} - ${p.modelname} ",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal),),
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
      modelnoController.text = selected.modelno ?? '';
      vehilcletypeController.text= selected.vehilcletype ?? '';
      brandnameController.text= selected.brandname ?? '';
      modelnameController.text= selected.modelname ?? '';
      modelyearController.text= selected.modelyear ?? '';
      enginecapacityController.text= selected.enginecapacity ?? '';
      petroldieselController.text= selected.petroldiesel ?? '';
      originController.text= selected.origin ?? '';
      cashpriceController.text= selected.cashprice ?? '';
      hppriceController.text= selected.hpprice ?? '';
      downpaymentController.text= selected.downpayment ?? '';
      loanamountController.text= selected.loanamount ?? '';


    });

    // Automatically search after user selects spare part
    // _searchData();

  }
}

Future<List<CodeName>> fetchCodeName(TextEditingController controller,String tableName) async {
  final String apiBase = ConfigManager.defaultBaseUrl + "/api/D3VehicleMast";
  try {
    final uri = Uri.parse(
      "$apiBase"
      "?account=${GlobalData.DatabaseName}"
      "&modelno=${controller.text}"
    );
   // print (uri);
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
   required this.loanamount


  });

}







