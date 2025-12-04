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
import 'vcs_1_yearly_sales_report_screen.dart';
import 'vcs_2_monthly_sales_report_screen.dart';
import 'vcs_3_detail_sales_report_screen.dart';


final ddmmyyyy = DateFormat('dd-MM-yyyy'); // Example: 08 Nov

void main() {
  runApp(const MaterialApp(home: vcs_0_sales_enquiry_screen()));
}

class vcs_0_sales_enquiry_screen extends StatefulWidget {
  const vcs_0_sales_enquiry_screen({Key? key}) : super(key: key);

  @override
  State<vcs_0_sales_enquiry_screen> createState() => _vcs_0_sales_enquiry_screenState();
}

class _vcs_0_sales_enquiry_screenState extends State<vcs_0_sales_enquiry_screen> {
  final String apiBase = ConfigManager.defaultBaseUrl + "/api/D3VhInvoiceMastSalesEnq";
  final _formKey = GlobalKey<FormState>();
  final _salesNoFromController = TextEditingController(text: '0');
  final _salesNoToController = TextEditingController(text: 'ZZZZZZZZZZ');
  DateTime? _dateFrom;
  DateTime? _dateTo;
  List<String> _soldToList = ["ALL"];   // default values
  String _soldTo = "ALL";
  String _soldType = "ALL";
  bool _loading = false;
  List<dynamic> _results = [];
  Map<String, double> _monthlyTotals = {};
  Map<String, int> _monthlyInvoices = {};
  Map<String, Map<String, int>> _newused = {};
  Map<String, Map<String, int>> _financetype = {};
  Map<String, Map<String, int>> _financeto = {};
  Map<String, Map<String, int>> _brand = {};
  Map<String, Map<String, int>> _tnewused = {};
  Map<String, Map<String, int>> _tfinancetype = {};
  Map<String, Map<String, int>> _tfinanceto = {};
  Map<String, Map<String, int>> _tbrand = {};
  int _totalInvoices = 0;
  int _totalnew = 0;
  int _totalused = 0;
  int _totalcash = 0;
  int _totalownfinance = 0;
  int _totalotherfinance = 0;

  double _totalSales = 0;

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
    _soldTo = "Loading...";
  });

  try {
    final uri = Uri.parse(
      "${ConfigManager.defaultBaseUrl}/api/Financiercode"
      "?account=${GlobalData.DatabaseName}"
      "&financiertype=$_soldType"

    );
// print (uri);
    final res = await http.get(uri);
    final data = json.decode(res.body);

    if (data["valid"] == true) {
      List<dynamic> list = data["data"] ?? [];

      setState(() {
        _soldToList = ["ALL"]; // always include ALL first

        for (var row in list) {
          _soldToList.add(row["financiercode"]);
        }

        _soldTo = "ALL";
      });
    } else {
      setState(() {
        _soldToList = ["ALL"];
        _soldTo = "ALL";
      });
    }
  } catch (e) {
    setState(() {
      _soldToList = ["ALL"];
      _soldTo = "ALL";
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
      _totalnew = 0;
      _totalused = 0;
      _totalcash = 0;
      _totalownfinance = 0;
      _totalotherfinance = 0;

      _totalSales = 0;
      _newused = {};
      _financetype = {};
      _financeto = {};
      _brand = {};
      _tnewused = {};
      _tfinancetype = {};
      _tfinanceto = {};
      _tbrand = {};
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
        "&soldtype=$_soldType",
      );

      final res = await http.get(uri);
      final data = json.decode(res.body);

      if (data["valid"] == true && data["data"] is List) {
        _results = data["data"];
        _monthlyTotals = {};
        _monthlyInvoices = {};
        _totalInvoices = 0;
        _totalnew = 0;
        _totalused = 0;
        _totalcash = 0;
        _totalownfinance = 0;
        _totalotherfinance = 0;
        _totalSales = 0;
        _newused = {};
        _financetype = {};
        _financeto = {};
        _brand = {};
        _tnewused = {};
        _tfinancetype = {};
        _tfinanceto = {};
        _tbrand = {};

        for (var sale in _results) {
          final dateStr = sale['trandate'] ?? '';
          if (dateStr.isEmpty) continue;

          final date = DateFormat('dd-MM-yyyy').parse(dateStr);
          final monthKey = DateFormat('yyyy-MM').format(date);

          String amtStr = sale['tranamt']?.toString() ?? '0';
          amtStr = amtStr.replaceAll(',', '').trim();
          final amount = double.tryParse(amtStr) ?? 0;
          String newused = sale['newused']?.toString().toUpperCase() == "NEW" ? "NEW" : "USED";
          String financetype = sale['transoldtype']?.toString() ?? '';
	  // Force into one of 3 groups
 	  if (financetype != "CASH" &&
	    financetype != "OWN-FINANCE" &&
 	    financetype != "OTHER-FINANCE") {
 	    financetype = "CASH";
	   }

           String financeto = (sale['transoldto']?.toString().toUpperCase() ?? '-')
  	   .replaceAll('.', '')
  	   .trim()
  	   .split(RegExp(r'\s+'))
  	   .where((w) => w.isNotEmpty)
   	  .map((w) => w[0])
   	  .join('');

	   String brand = sale['brand']?.toString().toUpperCase() ?? '-';
  	


          _monthlyTotals[monthKey] = (_monthlyTotals[monthKey] ?? 0) + amount;
          _monthlyInvoices[monthKey] = (_monthlyInvoices[monthKey] ?? 0) + 1;
          _totalInvoices++;
          _totalSales += amount;

          // ---- NEW / USED COUNTS ----  
         _newused[monthKey] ??= {"NEW": 0, "USED": 0};
         _newused[monthKey]![newused] = (_newused[monthKey]![newused] ?? 0) + 1;

	 if (newused.toUpperCase() == "NEW") {
	  _totalnew++;
	 } else {
	  _totalused++;
	 }

	_tnewused["TOTAL"] ??= {"NEW": 0, "USED": 0};
	_tnewused["TOTAL"]![newused] = (_tnewused["TOTAL"]![newused] ?? 0) + 1;

           // ---- CASH / OWN-FINANCE , OTHER-FINANCE COUNTS ----  
         _financetype[monthKey] ??= {"CASH": 0, "OWN-FINANCE": 0, "OTHER-FINANCE": 0};
         _financetype[monthKey]![financetype] = (_financetype[monthKey]![financetype] ?? 0) + 1;  
         _tfinancetype["TOTAL"] ??= {"CASH": 0, "OWN-FINANCE": 0, "OTHER-FINANCE": 0};
         _tfinancetype["TOTAL"]![financetype] = (_tfinancetype["TOTAL"]![financetype] ?? 0) + 1;
	 if (financetype == "OTHER-FINANCE") {
 	   _financeto[monthKey] ??= {};
 	   _financeto[monthKey]![financeto] =
    	  (_financeto[monthKey]![financeto] ?? 0) + 1;

	  _tfinanceto["TOTAL"] ??= {};
 	  _tfinanceto["TOTAL"]![financeto] =
    	  (_tfinanceto["TOTAL"]![financeto] ?? 0) + 1;

	 }
         if (financetype.toUpperCase() == "CASH") _totalcash++;
         if (financetype.toUpperCase() == "OWN-FINANCE") _totalownfinance++;
         if (financetype.toUpperCase() == "OTHER-FINANCE") _totalotherfinance++;
         //brand
	  _brand[monthKey] ??= {}; _brand[monthKey]![brand] = (_brand[monthKey]![brand] ?? 0) + 1;
	  _tbrand["TOTAL"] ??= {};
	  _tbrand["TOTAL"]![brand] = (_tbrand["TOTAL"]![brand] ?? 0) + 1;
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
    final dfText = _dateFrom == null ? '' : DateFormat('dd-MM-yyyy').format(_dateFrom!);
    final dtText = _dateTo == null ? '' : DateFormat('dd-MM-yyyy').format(_dateTo!);

    return Scaffold(
      appBar: StandardAppBar(title: "Vehicle Customer Sales Enquiry", 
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
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _soldType,
                              decoration: const InputDecoration(
                                labelText: "Sales Type",
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(value: "ALL", child: Text("ALL",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "CASH", child: Text("CASH",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "OWN-FINANCE", child: Text("OWN-FINANCE",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "OTHER-FINANCE", child: Text("OTHER-FINANCE",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                ],
            		     onChanged: (v) async {
   			      setState(() => _soldType = v ?? "ALL");
  			       setState(() {
      				_soldToList = ["ALL"];
     				_soldTo = "ALL";
   				 });

				if (_soldType.toUpperCase() == "OWN-FINANCE" || _soldType.toUpperCase() == "OTHER-FINANCE") {
				 await _loadSoldToList();				
				}
			      },

                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _soldTo,
                              decoration: const InputDecoration(
                                labelText: "Sold To",
                                border: OutlineInputBorder(),
                              ),
                            items: _soldToList
    			    .map((e) => DropdownMenuItem(value: e, child: Text(e,style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))))
    			    .toList(),
 			    onChanged: (v) {
   				 setState(() => _soldTo = v ?? "ALL");
 			     },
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

		     
		         ElevatedButton.icon(
 			 icon: const Icon(Icons.list_alt),
 			 label: const Text("Print"),
 			   onPressed: (_results.isEmpty )
    			  ? null // disabled when no data
     			 : () {
      			    Navigator.push(
          			  context,
           			 MaterialPageRoute(
            			  builder: (context) => vcs_1_yearly_sales_report_screen(
              			  monthlyTotals: _monthlyTotals,
              			  monthlyInvoices: _monthlyInvoices,
              			  totalInvoices: _totalInvoices,
              			  totalnew: _totalnew,
              			  totalused: _totalused,
              			  totalcash: _totalcash,
              			  totalownfinance: _totalownfinance,
              			  totalotherfinance: _totalotherfinance,

               			  totalSales: _totalSales,
               			  year: _dateFrom?.year ?? DateTime.now().year,
                                  datefrom: _dateFrom,
                                  dateto: _dateTo,
                                  newused: _newused,
                                  financetype: _financetype,
				  financeto: _financeto,
				  brand: _brand,
                                  tnewused: _tnewused,
                                  tfinancetype: _tfinancetype,
				  tfinanceto: _tfinanceto,
				  tbrand: _tbrand,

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
                            final displayMonth = DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));

                            return Card(
                              child: ListTile(
                               title: Row(
				  mainAxisAlignment: MainAxisAlignment.spaceBetween,
 				 children: [
  				  Text("$displayMonth [ $invoices ]",style: const TextStyle(fontWeight: FontWeight.bold),),
				    Expanded(
				      child: Text(
				        NumberFormat('#,##0.00').format(total),
				        style: const TextStyle(fontWeight: FontWeight.bold),
				        textAlign: TextAlign.right,   // 👈 TRUE RIGHT JUSTIFY
				      ),
 				   ),
 				 ],
				),

subtitle: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text("New: ${_newused[monthKey]?["NEW"] ?? 0} Used: ${_newused[monthKey]?["USED"] ?? 0}"),
    Text("Cash: ${_financetype[monthKey]?["CASH"] ?? 0} Own: ${_financetype[monthKey]?["OWN-FINANCE"] ?? 0} other: ${_financetype[monthKey]?["OTHER-FINANCE"] ?? 0}"),
  Text(
    
    _brand[monthKey]!.entries
        .map((e) => "${e.key}: ${e.value}")
        .join(" | "), // join all entries with " | " separator
    style: const TextStyle(fontSize: 14, color: Colors.black),
  ),


//if (_financetype[monthKey]?["OTHER-FINANCE"] != 0) ...[
 // const SizedBox(height: 4),
  //Text(
   // "OthFin:" +
   // _financeto[monthKey]!.entries
      //  .map((e) => "${e.key}: ${e.value}")
       // .join(" | "), // join all entries with " | " separator
    //style: const TextStyle(fontWeight: FontWeight.bold),
 // ),
// ],
],
),

                           
                                onTap: () {
                                  final monthSales = _results.where((e) {
                                    final date = DateFormat('dd-MM-yyyy').parse(e['trandate']);
                                    return DateFormat('yyyy-MM').format(date) == monthKey;
                                  }).toList();

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DisplaySalesMonthScreen(
                                        monthKey: monthKey,
                                        sales: monthSales,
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
  children: [
    Expanded(
      child: Text("Yearly Total [ $_totalInvoices ]",style: const TextStyle(fontWeight: FontWeight.bold),),
    ),

    Expanded(
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          NumberFormat('#,##0.00').format(_totalSales),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    ),
  ],
),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
       				 Text("NEW ${_tnewused["TOTAL"]?["NEW"] ?? 0}   |   USED ${_tnewused["TOTAL"]?["USED"] ?? 0}"),

       				 Text("Cash ${_tfinancetype["TOTAL"]?["CASH"] ?? 0}   |  "
          				   "Own ${_tfinancetype["TOTAL"]?["OWN-FINANCE"] ?? 0}   |  "
          				   "Other ${_tfinancetype["TOTAL"]?["OTHER-FINANCE"] ?? 0}"),

      				  if ((_tfinanceto["TOTAL"] ?? {}).isNotEmpty) ...[
        				  const SizedBox(height: 4),
         				 Text(
         				   "Other Finance To: " +
         				   _tfinanceto["TOTAL"]!.entries
             				   .map((e) => "${e.key}:${e.value}")
             				   .join(" | "),
         				 ),
      				  ],
      				  const SizedBox(height: 4),
      				  Text(
      				    "" +
        				  _tbrand["TOTAL"]!.entries
            				  .map((e) => "${e.key}:${e.value}")
            				  .join(" | "),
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






class DisplaySalesMonthScreen extends StatelessWidget {
  final String monthKey;
  final List<dynamic> sales;
  const DisplaySalesMonthScreen({Key? key, required this.monthKey, required this.sales}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final displayMonth = DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    return Scaffold(
       appBar: StandardAppBar(title: "Sales For - $displayMonth", 
                         fileName: getCallerFileName().replaceAll('.dart', ''),),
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
             	builder: (_) => vcs_2_monthly_sales_report_screen(
                 monthKey: monthKey,
                 sales: sales,
                  ),
          	 ),
         	);
      	       },
	      ),
             ],
          ),

       Align(alignment: Alignment.centerLeft,child: 
             Text("  Sales For Month [$monthKey]",style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),),),
      
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: sales.length,
              itemBuilder: (context, index) {
                final item = sales[index];
                final amount = double.tryParse(
                        item['tranamt']?.toString().replaceAll(',', '').trim() ?? "0") ??
                    0;
              return Card(
 		 child: ListTile(

title: Row(
  children: [
    Expanded(
      child: Text('${item['trancode'] ?? ''}  ${item['trandate'] ?? ''}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
    ),

    Expanded(
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          NumberFormat('#,##0.00').format(amount),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    ),
  ],
),


  		  subtitle: Column(
    		  crossAxisAlignment: CrossAxisAlignment.start,
    		  children: [
     		   Text(item['transoldname'] ?? '-'),
                   Text('${item['newused'] ?? ''} ${item['brand'] ?? ''}  ${item['model'] ?? ''}'),
                   Text('${item['vehno'] ?? ''} ${item['colour'] ?? ''}'),
                   Text('${item['engno'] ?? ''} ${item['chsno'] ?? ''}'),
                   Text('${item['transoldtype'] ?? ''} ${item['transoldto'] ?? ''}'),
		   if (item['transoldtype'] == "OWN-FINANCE" ||
 		       item['transoldtype'] == "OTHER-FINANCE") 
                ...[
                    Text('Hp Price : ${item['hpprice'] ?? ''}'),
                    Text('Downpayment : ${item['downpayment'] ?? ''}'),
                    Text('Loan Amount : ${item['loan'] ?? ''}'),
                    Text('Period : ${item['period'] ?? ''}Months'),
                    Text('Rate : ${item['rate'] ?? ''}%'),
                    Text('Finance Charges : ${item['finchg'] ?? ''}'),
                    Text('Balance Payable : ${item['balpay'] ?? ''}'),
 		    Text('${item['minstno'] ?? ''} X ${item['minstamt'] ?? ''}' + ' ' +  '${item['linstno'] ?? ''} X ${item['linstamt'] ?? ''}'),
                   ]
    		


    		  ],
   		 ),

  		  onTap: () {
    		  Navigator.push(
     		   context,
      		  MaterialPageRoute(

       		      builder: (_) => vcs_3_detail_sales_report_screen(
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
}







