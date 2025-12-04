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
import 'hprcp_1_yearly_sales_report_screen.dart';
import 'hprcp_2_monthly_sales_report_screen.dart';
import 'hprcp_3_detail_sales_report_screen.dart';


final ddmmyyyy = DateFormat('dd-MM-yyyy'); // Example: 08 Nov

void main() {
  runApp(const MaterialApp(home: hprcp_0_sales_enquiry_screen()));
}

class hprcp_0_sales_enquiry_screen extends StatefulWidget {
  const hprcp_0_sales_enquiry_screen({Key? key}) : super(key: key);

  @override
  State<hprcp_0_sales_enquiry_screen> createState() => _hprcp_0_sales_enquiry_screenState();
}

class _hprcp_0_sales_enquiry_screenState extends State<hprcp_0_sales_enquiry_screen> {
  final String apiBase = ConfigManager.defaultBaseUrl + "/api/D3HpReceiptMastEnq";
  final _formKey = GlobalKey<FormState>();
  final _salesNoFromController = TextEditingController(text: '0');
  final _salesNoToController = TextEditingController(text: 'ZZZZZZZZZZ');
  DateTime? _dateFrom;
  DateTime? _dateTo;
  String _financeType = "ALL";
  String _receiptType = "ALL";
  bool _loading = false;
  List<dynamic> _results = [];
  Map<String, double> _monthlyTotals = {};
  Map<String, int> _monthlyInvoices = {};
  int _totalInvoices = 0;
  double _totalSales = 0;
  Map<String, Map<String, double>> _paymenttype = {};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    //_dateFrom = DateTime(now.year, 1, 1);
    //_dateTo = DateTime(now.year, 12, 31);
   _dateFrom = DateTime(now.year, now.month, 1);
   _dateTo = DateTime(now.year, now.month + 1, 1).subtract(const Duration(days: 1));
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
        "&receipttype=$_receiptType",
      );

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
          final dateStr = sale['trandate'] ?? '';
          if (dateStr.isEmpty) continue;

          final date = DateFormat('dd-MM-yyyy').parse(dateStr);
          final monthKey = DateFormat('yyyy-MM').format(date);

          String amtStr = sale['totalpaid']?.toString() ?? '0';
          amtStr = amtStr.replaceAll(',', '').trim();
          final amount = double.tryParse(amtStr) ?? 0;
          String paymenttype = sale['paymenttype']?.toString() ?? '';
          String fincode = sale['fincode']?.toString() ?? '';
          String paymentgroup = [fincode,paymenttype].where((v) => v.isNotEmpty).join(" : ");
          _paymenttype[monthKey] ??= {};  
          _paymenttype[monthKey]![paymentgroup] ??= 0;      
          _paymenttype[monthKey]![paymentgroup] = (_paymenttype[monthKey]![paymentgroup] ?? 0) + amount;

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
      appBar: StandardAppBar(title: "Loan Receipt Enquiry", 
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
                                labelText: "Receipt No From",
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _salesNoToController,
                              decoration: const InputDecoration(
                                labelText: "Receipt No To",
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
                              onChanged: (v) => setState(() => _financeType = v ?? "ALL"),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _receiptType,
                              decoration: const InputDecoration(
                                labelText: "Receipt Type",
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(value: "ALL", child: Text("ALL",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "CASH", child: Text("CASH",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "CHEQUE", child: Text("CHEQUE",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "BANKIN", child: Text("BANKIN",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "CREDIT CARD", child: Text("CREDIT CARD",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "TRADEIN", child: Text("TRADEIN",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "INSURAN-CLAIM", child: Text("INSURAN-CLAIM",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "WRITEOFF", child: Text("WRITEOFF",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "WANGPOS", child: Text("WANGPOS",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "OTHER", child: Text("OTHER",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),
                                DropdownMenuItem(value: "VOUCHER", child: Text("VOUCHER",style: const TextStyle(fontSize: 12,fontWeight: FontWeight.normal,))),



                              ],
                              onChanged: (v) => setState(() => _receiptType = v ?? "ALL"),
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
            			  builder: (context) => hprcp_1_yearly_sales_report_screen(
              			  monthlyTotals: _monthlyTotals,
              			  monthlyInvoices: _monthlyInvoices,
              			  totalInvoices: _totalInvoices,
               			  totalSales: _totalSales,
               			  year: _dateFrom?.year ?? DateTime.now().year,
                                  datefrom: _dateFrom,
                                  dateto: _dateTo,
                                  paymenttype: _paymenttype,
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
                      Text("Receipts From ${_dateFrom == null ? '' : ddmmyyyy.format(_dateFrom!)} "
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



subtitle:
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: _paymenttype[monthKey]!.entries.map((e) {
    return Text(
      "${e.key}: ${NumberFormat('#,##0.00').format(e.value)}",
      style: const TextStyle(fontSize: 14, color: Colors.black),
    );
  }).toList(),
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
			      mainAxisAlignment: MainAxisAlignment.spaceBetween, // pushes text left & right
  			    children:  [
    			    Text("Yearly Total",style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),),
     			    Text(NumberFormat('#,##0.00').format(_totalSales),style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),),

     			   ],
  			  ),
                                subtitle: Text("Total Receipts: $_totalInvoices", style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold)),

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
             	builder: (_) => hprcp_2_monthly_sales_report_screen(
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
                        item['totalpaid']?.toString().replaceAll(',', '').trim() ?? "0") ??
                    0;
              return Card(
 		 child: ListTile(

 

				title: Row(
 				 children: [
  				  Expanded(
   				   child: Text(item['trancode'] ?? '',style: const TextStyle(fontSize: 12,fontWeight: FontWeight.bold),),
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
    		    Text("${item['trandate'] ?? ''}  ${item['paymenttype'] ?? ''}"),
     		    Text(item['name'] ?? '-'),
     		    Text(item['vehicleno'] ?? '-'),
     		    Text(item['receiptdesc'] ?? '-'),

    		  ],
   		 ),
  		
  		  onTap: () {
    		  Navigator.push(
     		   context,
      		  MaterialPageRoute(

       		      builder: (_) => hprcp_3_detail_sales_report_screen(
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








