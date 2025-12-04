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
  runApp(const MaterialApp(home: sp_0_balance_enquiry_screen()));
}

class sp_0_balance_enquiry_screen extends StatefulWidget {
  const sp_0_balance_enquiry_screen({Key? key}) : super(key: key);

  @override
  State<sp_0_balance_enquiry_screen> createState() => _sp_0_balance_enquiry_screenState();
}

class _sp_0_balance_enquiry_screenState extends State<sp_0_balance_enquiry_screen> {
  final String apiBase = ConfigManager.defaultBaseUrl + "/api/D3SparepartBalEnq";
  final _formKey = GlobalKey<FormState>();
  final _sparepartNoController = TextEditingController(text: 'ALL');
  final _sparepartNameController = TextEditingController(text: ' ');
  final _brandController = TextEditingController(text: ' ');
  final _groupController = TextEditingController(text: ' ');
  final _locationController = TextEditingController(text: ' ');
  final _shelfnoController = TextEditingController(text: ' ');
  final _oemnoController = TextEditingController(text: ' ');
  final _modelController = TextEditingController(text: ' ');
  final _sellingpriceController = TextEditingController(text: ' ');
  final _installpriceController = TextEditingController(text: ' ');
  final _minpriceController = TextEditingController(text: ' ');
  final _discountpercentController = TextEditingController(text: ' ');
  final _dealerapriceController = TextEditingController(text: ' ');
  final _dealerbpriceController = TextEditingController(text: ' ');
  final _dealercpriceController = TextEditingController(text: ' ');
  final _dealerdpriceController = TextEditingController(text: ' ');

  DateTime? _dateTo;
  bool _loading = false;
  List<dynamic> _results = [];
  Map<String, double> _monthlyTotals = {};
  Map<String, int> _monthlyInvoices = {};

  int _totalInvoices = 0;
  double _totalSales = 0;
  String tablename = "SPAREPART_MAST";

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
   //print (_sparepartNoController.text);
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
        "&codeno=${encodeParam(_sparepartNoController.text)}",

      );
//print (uri);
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
          String amtStr = sale['tranqty']?.toString() ?? '0';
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
    _sparepartNoController.dispose();
    _sparepartNameController.dispose();
    _brandController.dispose();
    _groupController.dispose();
    _locationController.dispose();
    _shelfnoController.dispose();
    _oemnoController.dispose();
    _modelController.dispose();
    _sellingpriceController.dispose();
    _installpriceController.dispose();
    _minpriceController.dispose();
    _discountpercentController.dispose();
    _dealerapriceController.dispose();
    _dealerbpriceController.dispose();
    _dealercpriceController.dispose();
    _dealerdpriceController.dispose();



    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dtText = _dateTo == null ? '' : DateFormat('dd-MM-yyyy').format(_dateTo!);
    return Scaffold(
      appBar: StandardAppBar(title: "Sparepart Balance Enquiry", 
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
			  controller: _sparepartNoController,
   			  style: const TextStyle(fontSize: 12),
 			  decoration: InputDecoration(
   			  labelText: "Sparepart No",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
    			  suffixIcon: IconButton(
     			   icon: const Icon(Icons.search),
     			   onPressed: () => _searchCodeName			    				(context,_sparepartNoController,"SPAREPART_MAST",
				_sparepartNameController,
				_brandController,
				_groupController,
				_locationController,
				_shelfnoController,
				_oemnoController,
				_modelController,
				_sellingpriceController,
				_installpriceController,
				_minpriceController,
				_discountpercentController,
				_dealerapriceController,
				_dealerbpriceController,
				_dealercpriceController,
				_dealerdpriceController,

				),
  			   ),
   			  ),
  			 ),
			),
                        const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _sparepartNameController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Sparepart Name",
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
			  controller: _brandController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Brand",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
			const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _groupController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Group",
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
			  controller: _locationController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Location",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
			const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _shelfnoController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Shelf/Rack No",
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
			  controller: _oemnoController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "OEM No",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
			const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _modelController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "For Model",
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
			  controller: _sellingpriceController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Selling Price",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
			const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _installpriceController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Installation Charges",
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
			  controller: _minpriceController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Minimum Price",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
			const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _discountpercentController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Maximum Discount %",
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
			  controller: _dealerapriceController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Dealer Price Class A",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
			const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _dealerbpriceController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Dealer Price Class B",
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
			  controller: _dealercpriceController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Dealer Price Class C",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
			const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _dealerdpriceController,
   			  style: const TextStyle(fontSize: 12),
    			  readOnly: true,      
 			  decoration: InputDecoration(
   			  labelText: "Dealer Price Class D",
      			  labelStyle: TextStyle(color: Colors.blue[900],),
    			  border: const OutlineInputBorder(),
			  floatingLabelBehavior: FloatingLabelBehavior.always,
   			  ),
  			 ),
			),
                        ],
                      ),
                     // const SizedBox(height: 8),
                     // Wrap(
                         //spacing: 8, // horizontal spacing between buttons
 			// runSpacing: 8, // vertical spacing when wrapped
 			// alignment: WrapAlignment.center,
                       // children: [
                         // ElevatedButton.icon(
                           // onPressed: _searchData,
                           // icon: const Icon(Icons.search),
                            //label: const Text("Search"),
                          //),
		       // ],
                     // ),

                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (_results.isEmpty)
                  const Center(child: Text("No records found"))
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("As At ${_dateTo == null ? '' : ddmmyyyy.format(_dateTo!)} ", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      Text("${_sparepartNoController.text} ", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      Text("${_sparepartNameController.text}", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),

                      const SizedBox(height: 8),
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: _monthlyTotals.keys.length + 1,
                        itemBuilder: (context, index) {
                          if (index < _monthlyTotals.keys.length) {
    			   final locKey = _monthlyTotals.keys.elementAt(index);
     			   final total = _monthlyTotals[locKey]!;
     			   final invoices = _monthlyInvoices[locKey] ?? 0;

                            return Card(
                              child: ListTile(

				title: Row(
 				 children: [
  				  Expanded(
   				   child: Text("Location-${locKey}",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.bold),),
   				 ),

 				 ],
				),


                                subtitle: Text("Balance Qty : ${NumberFormat('#,##0.00').format(total)}",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,)),
 
                               
                              ),
                            );
                          } else {

                          }
                        },
                      ),
                    ],
                  ),
              ],
            ),
    );
  }

Future<void> _searchCodeName(BuildContext context,
         TextEditingController codeController,
         String tableName,
         TextEditingController nameController,
         TextEditingController brandController,
         TextEditingController groupController,
         TextEditingController locationController,
         TextEditingController shelfnoController,
         TextEditingController oemnoController,
         TextEditingController modelController,
         TextEditingController cashpriceController,
         TextEditingController installchargesController,
         TextEditingController minsalespriceController,
         TextEditingController maxdiscountController,
         TextEditingController dealerapriceController,
         TextEditingController dealerbpriceController,
         TextEditingController dealercpriceController,
         TextEditingController dealerdpriceController,
) 
  async {
  final codes = await fetchCodeName(codeController,tableName,);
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
                title: Text("${p.code} - ${p.name} ",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal),),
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
      codeController.text = selected.code ?? '';
      nameController.text= selected.name ?? '';
      brandController.text= selected.brand ?? '';
      groupController.text= selected.group ?? '';
      locationController.text= selected.location ?? '';
      shelfnoController.text= selected.shelfno ?? '';
      oemnoController.text= selected.oemno ?? '';
      modelController.text= selected.model ?? '';
      cashpriceController.text= selected.cashprice ?? '';
      installchargesController.text= selected.installcharges ?? '';
      minsalespriceController.text= selected.minsalesprice ?? '';
      maxdiscountController.text= selected.maxdiscount ?? '';
      dealerapriceController.text= selected.dealeraprice ?? '';
      dealerbpriceController.text= selected.dealerbprice ?? '';
      dealercpriceController.text= selected.dealercprice ?? '';
      dealerdpriceController.text= selected.dealerdprice ?? '';

    });

    // Automatically search after user selects spare part
     _searchData();

  }
}

Future<List<CodeName>> fetchCodeName(TextEditingController controller,String tableName) async {
  final String apiBase = ConfigManager.defaultBaseUrl + "/api/D3SparepartMast";
  try {
    final uri = Uri.parse(
      "$apiBase"
      "?account=${GlobalData.DatabaseName}"
      "&code=${controller.text}"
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
        code: item["code"].toString(),
        name: item["name"].toString(),
        brand: item["brand"].toString(),
        group: item["group"].toString(),
        location: item["location"].toString(),
        shelfno: item["shelfno"].toString(),
        oemno: item["oemno"].toString(),
        model: item["model"].toString(),
        cashprice: item["cashprice"].toString(),
        installcharges: item["installcharges"].toString(),
        minsalesprice: item["minsalesprice"].toString(),
        maxdiscount: item["maxdiscount"].toString(),
        dealeraprice: item["dealeraprice"].toString(),
        dealerbprice: item["dealerbprice"].toString(),
        dealercprice: item["dealercprice"].toString(),
        dealerdprice: item["dealerdprice"].toString(),

      );
    }).toList();
  } catch (e) {
    print("Error fetching Code Name: $e");
    return [];
  }
}



}

class CodeName {
  final String code;
  final String name;
  final String brand;
  final String group;
  final String location;
  final String shelfno;
  final String oemno;
  final String model;
  final String cashprice;
  final String installcharges;
  final String minsalesprice;
  final String maxdiscount;
  final String dealeraprice;
  final String dealerbprice;
  final String dealercprice;
  final String dealerdprice;

  CodeName({
   required this.code,
   required this.name,
   required this.brand,
   required this.group,
   required this.location,
   required this.shelfno,
   required this.oemno,
   required this.model,
   required this.cashprice,
   required this.installcharges,
   required this.minsalesprice,
   required this.maxdiscount,
   required this.dealeraprice,
   required this.dealerbprice,
   required this.dealercprice,
   required this.dealerdprice

  });
}







