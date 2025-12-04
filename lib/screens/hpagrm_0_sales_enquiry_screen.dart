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
import 'hpagrm_1_yearly_sales_report_screen.dart';
import 'hpagrm_2_monthly_sales_report_screen.dart';
import 'hpagrm_3_detail_sales_report_screen.dart';


final ddmmyyyy = DateFormat('dd-MM-yyyy'); // Example: 08 Nov

void main() {
  runApp(const MaterialApp(home: hpagrm_0_sales_enquiry_screen()));
}

class hpagrm_0_sales_enquiry_screen extends StatefulWidget {
  const hpagrm_0_sales_enquiry_screen({Key? key}) : super(key: key);

  @override
  State<hpagrm_0_sales_enquiry_screen> createState() => _hpagrm_0_sales_enquiry_screenState();
}

class _hpagrm_0_sales_enquiry_screenState extends State<hpagrm_0_sales_enquiry_screen> {
  final String apiBase = ConfigManager.defaultBaseUrl + "/api/D3HpAgrmEnq";
  final _formKey = GlobalKey<FormState>();
  final _salesNoFromController = TextEditingController(text: '0');
  final _salesNoToController = TextEditingController(text: 'ZZZZZZZZZZ');
  DateTime? _dateFrom;
  DateTime? _dateTo;
  List<String> _soldToList = ["ALL"];   // default values
  String _financeType = "ALL";
  String _soldTo = "ALL";
  bool _loading = false;
  List<dynamic> _results = [];
  Map<String, double> _monthlyTotals = {};
  Map<String, int> _monthlyInvoices = {};
  int _totalInvoices = 0;
  double _totalSales = 0;
  Map<String, Map<String, Map<String, dynamic>>> _paymenttype = {};
  Map<String, Map<String, Map<String, dynamic>>> _yearlypaymenttype = {};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateFrom = DateTime(now.year, 1, 1);
    //_dateTo = DateTime(now.year, 12, 31);
  // _dateFrom = DateTime(now.year, now.month, 1);
   _dateTo = DateTime(now.year, now.month + 1, 1).subtract(const Duration(days: 1));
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
      "&financiertype=$_financeType"

    );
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
  //if (picked != null) {
  // setState(() {
   // if (isFrom) {
      // First day of month
     // _dateFrom = DateTime(picked.year, picked.month, 1);
   /// } else {
      // Last day of monthCC
     // _dateTo = DateTime(picked.year, picked.month + 1, 0);
  //  }
  // });
 // }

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
      _paymenttype = {};
      _yearlypaymenttype = {};
      _totalInvoices = 0;
      _totalSales = 0;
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
        "&financetype=$_financeType"
        "&financecode=$_soldTo",
      );

      //print (uri);
      final res = await http.get(uri);
      final data = json.decode(res.body);

      if (data["valid"] == true && data["data"] is List) {
        _results = data["data"];
        _monthlyTotals = {};
        _monthlyInvoices = {};
        _paymenttype = {};
        _totalInvoices = 0;
        _totalSales = 0;

        for (var sale in _results) {
          final dateStr = sale['agrmdate2'] ?? '';
          if (dateStr.isEmpty) continue;

          final date = DateFormat('dd-MM-yyyy').parse(dateStr);
          final monthKey = DateFormat('yyyy-MM').format(date);
          final yearKey = DateFormat('yyyy').format(date);

          String amtStr = sale['loanamt']?.toString() ?? '0';
          amtStr = amtStr.replaceAll(',', '').trim();
          final amount = double.tryParse(amtStr) ?? 0;
          final units = 1;
          String paymenttype = sale['fintype']?.toString() ?? '';
          String fincode = sale['fincode']?.toString() ?? '';
          String paymentgroup = [fincode,paymenttype].where((v) => v.isNotEmpty).join(" : ");
          _paymenttype[monthKey] ??= {}; 
 
         // _paymenttype[monthKey]![paymentgroup] ??= 0;      
         // _paymenttype[monthKey]![paymentgroup] = (_paymenttype[monthKey]![paymentgroup] ?? 0) + amount;
	_paymenttype[monthKey]![paymentgroup] ??= {
	  "amount": 0.0,
 	 "units": 0
	};
	_paymenttype[monthKey]![paymentgroup]!["amount"] =
   	 (_paymenttype[monthKey]![paymentgroup]!["amount"] ?? 0) + amount;

	_paymenttype[monthKey]![paymentgroup]!["units"] =
   	 (_paymenttype[monthKey]![paymentgroup]!["units"] ?? 0) + units;

	_yearlypaymenttype[yearKey] ??= {};
	_yearlypaymenttype[yearKey]![paymentgroup] ??= {
 	 "amount": 0.0,
 	 "units": 0
	};		

	_yearlypaymenttype[yearKey]![paymentgroup]!["amount"] =
   	 (_yearlypaymenttype[yearKey]![paymentgroup]!["amount"] ?? 0) + amount;

	_yearlypaymenttype[yearKey]![paymentgroup]!["units"] =
   	 (_yearlypaymenttype[yearKey]![paymentgroup]!["units"] ?? 0) + units;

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
    _salesNoFromController.dispose();
    _salesNoToController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dfText = _dateFrom == null ? '' : DateFormat('dd-MM-yyyy').format(_dateFrom!);
    final dtText = _dateTo == null ? '' : DateFormat('dd-MM-yyyy').format(_dateTo!);

    return Scaffold(
      appBar: StandardAppBar(title: "Loan Agreement Enquiry", 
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
                                labelText: "Agreement No From",
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _salesNoToController,
                              decoration: const InputDecoration(
                                labelText: "Agreement No To",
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
                                  labelText: "Agreement DateFrom",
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
                                  labelText: "Agreement DateTo",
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
                              value: _financeType,
                              decoration: const InputDecoration(
                                labelText: "Finance Type",
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(value: "ALL", child: Text("ALL",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "OWN-FINANCE", child: Text("OWN-FINANCE",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "OTHER-FINANCE", child: Text("OTHER-FINANCE",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                ],
            		     onChanged: (v) async {
   			      setState(() => _financeType = v ?? "ALL");
  			       setState(() {
      				_soldToList = ["ALL"];
     				_soldTo = "ALL";
   				 });

				if (_financeType.toUpperCase() == "OWN-FINANCE" || _financeType.toUpperCase() == "OTHER-FINANCE") {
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
                                labelText: "Financier Code",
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
            			  builder: (context) => hpagrm_1_yearly_sales_report_screen(
              			  monthlyTotals: _monthlyTotals,
              			  monthlyInvoices: _monthlyInvoices,
              			  totalInvoices: _totalInvoices,
               			  totalSales: _totalSales,
               			  year: _dateFrom?.year ?? DateTime.now().year,
                                  datefrom: _dateFrom,
                                  dateto: _dateTo,
                                  paymenttype: _paymenttype,
				  yearlypaymenttype: _yearlypaymenttype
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
                      Text("Agreement From ${_dateFrom == null ? '' : ddmmyyyy.format(_dateFrom!)} "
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
 				 children: [
  				  Expanded(
   				   child: Text("${displayMonth}",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.bold),),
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



subtitle: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    // your mapped list
    ..._paymenttype[monthKey]!.entries.map((e) {
      final amount = e.value["amount"] ?? 0;
      final units  = e.value["units"] ?? 0;
      return Text(
        "${e.key}: [${units}] loan ${NumberFormat('#,##0.00').format(amount)})",
        style: const TextStyle(fontSize: 14, color: Colors.black),
      );
    }).toList(),

    // 👉 add your extra row here
    const SizedBox(height: 4),

    Text(
      "Total ${invoices} loan (${NumberFormat('#,##0.00').format(total)}",  // <--- replace with your value
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: Colors.black,
      ),
    ),
  ],
),

                                onTap: () {
                                  final monthSales = _results.where((e) {
                                    final date = DateFormat('dd-MM-yyyy').parse(e['agrmdate2']);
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
    final yearKey = (_dateFrom?.year ?? DateTime.now().year).toString();     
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

subtitle: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    // your mapped list
                
    ..._yearlypaymenttype[yearKey]!.entries.map((e) {
      final amount = e.value["amount"] ?? 0;
      final units  = e.value["units"] ?? 0;
      return Text(
        "${e.key}: [${units}] loan (${NumberFormat('#,##0.00').format(amount)})",
        style: const TextStyle(fontSize: 14, color: Colors.black),
      );
    }).toList(),

    // 👉 add your extra row here
    const SizedBox(height: 4),

    Text(
      "Total ${_totalInvoices} loan ${NumberFormat('#,##0.00').format(_totalSales)}",  // <--- replace with your value
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: Colors.black,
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






class DisplaySalesMonthScreen extends StatelessWidget {
  final String monthKey;
  final List<dynamic> sales;

  const DisplaySalesMonthScreen({Key? key, required this.monthKey, required this.sales}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final displayMonth = DateFormat('MMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    return Scaffold(
       appBar: StandardAppBar(title: "Receipt For - $displayMonth", 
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
             	builder: (_) => hpagrm_2_monthly_sales_report_screen(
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
             Text("  Receipts For Month [$monthKey]",style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),),),
      
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: sales.length,
              itemBuilder: (context, index) {
                final item = sales[index];
                final amount = double.tryParse(
                        item['loanamt']?.toString().replaceAll(',', '').trim() ?? "0") ??
                    0;
              return Card(
 		 child: ListTile(

 

				title: Row(
 				 children: [
  				  Expanded(
   				   child: Text(item['agrmno'] ?? '',style: const TextStyle(fontSize: 12,fontWeight: FontWeight.bold),),
   				 ),
  				  Expanded(
   				   child: Align(
    				    alignment: Alignment.centerRight,
     				   child: Text(
     				     NumberFormat('#,##0.00').format(amount),
       				   style: const TextStyle(fontSize: 12,fontWeight: FontWeight.bold),
      				  ),
     				 ),
   				 ),
 				 ],
				),

  		  subtitle: Column(
    		  crossAxisAlignment: CrossAxisAlignment.start,
    		  children: [
		   Text('Agrm Date: ${item['agrmdate2'] ?? ''}'),
		   Text('Comm Date: ${item['commdate2'] ?? ''}'),

		   Text('${item['hirericno'] ?? ''}'),
		   Text('${item['hirername'] ?? ''}'),

                   Text('${item['newused'] ?? ''} ${item['brand'] ?? ''}  ${item['model'] ?? ''}'),
                   Text('${item['vehno'] ?? ''} ${item['colour'] ?? ''} '),
                   Text('${item['engno'] ?? ''} ${item['chsno'] ?? ''}'),
                   Text('${item['fintype'] ?? ''} ${item['fincode'] ?? ''}'),
		   if (item['fintype'] == "OWN-FINANCE" ||
 		       item['fintype'] == "OTHER-FINANCE") 
                ...[
                    Text('Hp Price : ${item['hpprice'] ?? ''}'),
                    Text('Downpayment : ${item['downpayment'] ?? ''}'),
                    Text('Loan Amount : ${item['loanamt'] ?? ''}'),
                    Text('Period : ${item['period'] ?? ''}Months'),
                    Text('Rate : ${item['intrate'] ?? ''}%'),
                    Text('Finance Charges : ${item['fincharges'] ?? ''}'),
                    Text('Balance Payable : ${item['balpay'] ?? ''}'),
 		    Text('${item['minstno'] ?? ''} X ${item['minstamt'] ?? ''}' + ' ' +  '${item['linstno'] ?? ''} X ${item['linstamt'] ?? ''}'),
                   ]
    		


    		  ],
   		 ),
  		
  		  onTap: () {
    		  Navigator.push(
     		   context,
      		  MaterialPageRoute(

       		      builder: (_) => hpagrm_3_detail_sales_report_screen(
              		    trancode: item['agrmno']?.toString() ?? '',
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








