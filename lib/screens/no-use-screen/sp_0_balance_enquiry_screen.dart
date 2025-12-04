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
  final _sparepartNoFromController = TextEditingController(text: 'ALL');
  final _sparepartNoToController = TextEditingController(text: 'ALL');
  final _locationController = TextEditingController(text: 'ALL');
  final _shelfnoController = TextEditingController(text: 'ALL');
  final _brandController = TextEditingController(text: 'ALL');
  final _categoryController = TextEditingController(text: 'ALL');
  final _typeController = TextEditingController(text: 'ALL');

  DateTime? _dateTo;
  bool _loading = false;
  List<dynamic> _results = [];
  Map<String, double> _monthlyTotals = {};
  Map<String, int> _monthlyInvoices = {};

  int _totalInvoices = 0;
  double _totalSales = 0;
  String tablename = "SPAREPART_MAST";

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
        "&codefrom=${_sparepartNoFromController.text}"
        "&codeto=${_sparepartNoToController.text}"
        "&location=${_locationController.text}"
        "&shelfno=${_shelfnoController.text}"
        "&brand=${_brandController.text}"
        "&category=${_categoryController.text}"
        "&type=${_typeController.text}"
        "&dateto=$dt",
      );
print(uri);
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

          final date = DateFormat('dd-MM-yyyy').parse(dateStr);
          final monthKey = DateFormat('yyyy-MM').format(date);

          String amtStr = sale['tranqty']?.toString() ?? '0';
          amtStr = amtStr.replaceAll(',', '').trim();
          final amount = double.tryParse(amtStr) ?? 0;
          _monthlyTotals[monthKey] = (_monthlyTotals[monthKey] ?? 0) + amount;
          _monthlyInvoices[monthKey] = (_monthlyInvoices[monthKey] ?? 0) + 1;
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
    _sparepartNoFromController.dispose();
    _sparepartNoToController.dispose();
    _locationController.dispose();
    _shelfnoController.dispose();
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
			  controller: _sparepartNoFromController,
   			  style: const TextStyle(fontSize: 12),
 			  decoration: InputDecoration(
   			  labelText: "Sparepart No From",
    			  border: const OutlineInputBorder(),
    			  suffixIcon: IconButton(
     			   icon: const Icon(Icons.search),
     			   onPressed: () => _searchCodeName			    (context,_sparepartNoFromController,"SPAREPART_MAST",),
  			   ),
   			  ),
  			 ),
			),
                        const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _sparepartNoToController,
   			  style: const TextStyle(fontSize: 12),
 			  decoration: InputDecoration(
   			  labelText: "Sparepart No To",
    			  border: const OutlineInputBorder(),
    			  suffixIcon: IconButton(
     			   icon: const Icon(Icons.search),
     			   onPressed: () => _searchCodeName			    			   			    (context,_sparepartNoToController,"SPAREPART_MAST",),
  			   ),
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
 			  decoration: InputDecoration(
   			  labelText: "Location",
    			  border: const OutlineInputBorder(),
    			  suffixIcon: IconButton(
     			   icon: const Icon(Icons.search),
     			   onPressed: () => _searchCodeName			    			   			    (context,_locationController,"SPAREPART_LOCATION_MAST",),
  			   ),
   			  ),
  			 ),
			),
                        const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _shelfnoController,
   			  style: const TextStyle(fontSize: 12),
 			  decoration: InputDecoration(
   			  labelText: "Shelf No/Rack No",
    			  border: const OutlineInputBorder(),
    			  suffixIcon: IconButton(
     			   icon: const Icon(Icons.search),
     			   onPressed: () => _searchCodeName			    			   			    (context,_shelfnoController,"SPAREPART_SHELF_MAST",),
  			   ),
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
 			  decoration: InputDecoration(
   			  labelText: "Brand",
    			  border: const OutlineInputBorder(),
    			  suffixIcon: IconButton(
     			   icon: const Icon(Icons.search),
     			   onPressed: () => _searchCodeName			    			   			    (context,_brandController,"SPAREPART_BRAND_MAST",),
  			   ),
   			  ),
  			 ),
			),
                          const SizedBox(width: 8),
			Expanded(
			 child: TextFormField(
			  controller: _categoryController,
   			  style: const TextStyle(fontSize: 12),
 			  decoration: InputDecoration(
   			  labelText: "Category",
    			  border: const OutlineInputBorder(),
    			  suffixIcon: IconButton(
     			   icon: const Icon(Icons.search),
     			   onPressed: () => _searchCodeName			    			   			    (context,_categoryController,"SPAREPART_CATEGORY_MAST",),
  			   ),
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
			  controller: _typeController,
   			  style: const TextStyle(fontSize: 12),
 			  decoration: InputDecoration(
   			  labelText: "Type",
    			  border: const OutlineInputBorder(),
    			  suffixIcon: IconButton(
     			   icon: const Icon(Icons.search),
     			   onPressed: () => _searchCodeName			    			   			    (context,_typeController,"SPAREPART_TYPE_MAST",),
  			   ),
   			  ),
  			 ),
  			),
                         const SizedBox(width: 8),
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickDate(context, false),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: "Date As At",
                                  border: OutlineInputBorder(),
                                ),
                                child: Text(dtText.isEmpty ? "Select" : dtText),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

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
                const SizedBox(height: 16),
                if (_results.isEmpty)
                  const Center(child: Text("No records found"))
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Sparepart Balance Enquiry As At ${_dateTo == null ? '' : ddmmyyyy.format(_dateTo!)} ", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),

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
                            final displayMonth = DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));

                            return Card(
                              child: ListTile(

				title: Row(
 				 children: [
  				  Expanded(
   				   child: Text(displayMonth,style: const TextStyle(fontSize: 12,fontWeight: FontWeight.bold),),
   				 ),
  				  Expanded(
   				   child: Align(
    				    alignment: Alignment.centerRight,
     				   child: Text(
     				     NumberFormat('#,##0.00').format(total),
       				   style: const TextStyle(fontSize: 12,fontWeight: FontWeight.bold),
      				  ),
     				 ),
   				 ),
 				 ],
				),


                                subtitle: Text("Invoices: $invoices",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,)),
 
                               
                              ),
                            );
                          } else {
                            return Card(
                              color: Colors.blue[50],
                              child: ListTile(
			    title: Row(
			      mainAxisAlignment: MainAxisAlignment.spaceBetween, // pushes text left & right
  			    children:  [
    			    Text("Yearly Total",style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),),
     			    Text(NumberFormat('#,##0.00').format(_totalSales),style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),),

     			   ],
  			  ),
                                subtitle: Text("Total Invoices: $_totalInvoices", style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold)),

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


Future<void> _searchCodeName(BuildContext context,TextEditingController controller,String tableName,) 
  async {
  final codes = await fetchCodeName(controller,tableName,);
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
                title: Text("${p.code} - ${p.name}",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal),),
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
      controller.text = selected.code;
    });
  }
}

Future<List<CodeName>> fetchCodeName(TextEditingController controller,String tableName) async {
  final String apiBase = ConfigManager.defaultBaseUrl + "/api/D3CodeName";
  try {
    final uri = Uri.parse(
      "$apiBase"
      "?account=${GlobalData.DatabaseName}"
      "&tablename=${tableName}"
      "&code=${controller.text}"
    );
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
  CodeName({required this.code, required this.name});
}







