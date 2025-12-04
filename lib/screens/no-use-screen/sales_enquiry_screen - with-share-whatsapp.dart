import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../widgets/standard_appbar.dart';
import '../utils/pdf_helper.dart'; // must exist and have generateSalesReport()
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
import 'package:share_plus/share_plus.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter/services.dart' show rootBundle;

void main() {
  runApp(const MaterialApp(home: SalesYearSummaryScreen()));
}

class SalesYearSummaryScreen extends StatefulWidget {
  const SalesYearSummaryScreen({Key? key}) : super(key: key);

  @override
  State<SalesYearSummaryScreen> createState() => _SalesYearSummaryScreenState();
}

class _SalesYearSummaryScreenState extends State<SalesYearSummaryScreen> {



  final String apiBase = ConfigManager.defaultBaseUrl + "/api/D3SalesTranSalesEnq";
  final _formKey = GlobalKey<FormState>();

  final _salesNoFromController = TextEditingController(text: '0');
  final _salesNoToController = TextEditingController(text: 'ZZZZZZZZZZ');
  DateTime? _dateFrom;
  DateTime? _dateTo;
  String _soldTo = "ALL";
  String _soldType = "ALL";
  bool _loading = false;
  List<dynamic> _results = [];
  Map<String, double> _monthlyTotals = {};
  Map<String, int> _monthlyInvoices = {};
  int _totalInvoices = 0;
  double _totalSales = 0;



//ConfigManager.getBaseUrl2()

  // 👇 ADD THIS FUNCTION HERE
Future<void> _generateSalesYearlySummaryExcel() async {
  final url = Uri.parse('${ConfigManager.defaultBaseUrl}/api/Excel/GenerateExcel');

  // Prepare headers
  final headers = ["Month", "Invoices", "Total Sales"];

  // Prepare rows
  final rows = _monthlyTotals.keys.map((monthKey) {
    final invoices = _monthlyInvoices[monthKey] ?? 0;
    final total = _monthlyTotals[monthKey] ?? 0.0;
    return [monthKey, invoices, total];
  }).toList();

  // Optional summary row
  final summaryRow = ["TOTAL", _totalInvoices, _totalSales];

  final body = jsonEncode({
    "title": "Yearly Sales Report (${_dateFrom?.year ?? DateTime.now().year})",
    "headers": headers,
    "rows": rows,
    "summaryRow": summaryRow,
  });

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 200) {
      final bytes = response.bodyBytes;
      final fileName = 'Yearly_Sales_Report_${_dateFrom?.year ?? DateTime.now().year}.xlsx';

      if (kIsWeb) {
        // For web
        WebDownloadHelper.downloadExcel(bytes, fileName);
      } else {
        // For mobile/desktop
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(bytes);
        await OpenFilex.open(file.path);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to generate Excel (HTTP ${response.statusCode})')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error generating Excel: $e')),
    );
  }
}










  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateFrom = DateTime(now.year, 1, 1);
    _dateTo = DateTime(now.year, 12, 31);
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
        "&soldto=$_soldTo",
      );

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

          String amtStr = sale['tranamt']?.toString() ?? '0';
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
    _salesNoFromController.dispose();
    _salesNoToController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dfText = _dateFrom == null ? '' : DateFormat('dd-MM-yyyy').format(_dateFrom!);
    final dtText = _dateTo == null ? '' : DateFormat('dd-MM-yyyy').format(_dateTo!);

    return Scaffold(
      appBar: const StandardAppBar(title: "Yearly Sales Summary"),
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
                              value: _soldTo,
                              decoration: const InputDecoration(
                                labelText: "Sold To",
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(value: "ALL", child: Text("ALL")),
                                DropdownMenuItem(value: "DEBTOR", child: Text("DEBTOR")),
                                DropdownMenuItem(value: "CREDITOR", child: Text("CREDITOR")),
                                DropdownMenuItem(value: "DEALER", child: Text("DEALER")),
                                DropdownMenuItem(value: "FINANCIER", child: Text("FINANCIER")),
                                DropdownMenuItem(value: "INSURANCE", child: Text("INSURANCE")),
                              ],
                              onChanged: (v) => setState(() => _soldTo = v ?? "ALL"),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _soldType,
                              decoration: const InputDecoration(
                                labelText: "Sold Type",
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(value: "ALL", child: Text("ALL")),
                                DropdownMenuItem(value: "CASH", child: Text("CASH")),
                                DropdownMenuItem(value: "CREDIT SALES", child: Text("CREDIT SALES")),
                              ],
                              onChanged: (v) => setState(() => _soldType = v ?? "ALL"),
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

		         Visibility(
			  visible: GlobalData.ReportYN.toUpperCase() == 'YES', // ✅ hide if not YES
			
		         child: ElevatedButton.icon(
 			 icon: const Icon(Icons.list_alt),
 			 label: const Text("Report"),
 			   onPressed: (_results.isEmpty || GlobalData.ReportYN.toUpperCase() != 'YES')
    			  ? null // disabled when no data
     			 : () {
      			    Navigator.push(
          			  context,
           			 MaterialPageRoute(
            			  builder: (_) => YearlySalesReportScreen(
              			  monthlyTotals: _monthlyTotals,
              			  monthlyInvoices: _monthlyInvoices,
              			  totalInvoices: _totalInvoices,
               			 totalSales: _totalSales,
               			 year: _dateFrom?.year ?? DateTime.now().year,
            			  ),
           			 ),
         			 );
      			  },
			 ),
         		),


			Visibility(
			  visible: GlobalData.EmailYN.toUpperCase() == 'YES', // ✅ hide if not YES
 
			 child: ElevatedButton.icon(
 			   onPressed: (_results.isEmpty || GlobalData.EmailYN.toUpperCase() != 'YES')
       			 ? null // disabled when no data
      			  : () {
         			EmailHelper.showEmailDialog(
           			context,
            			reportTitle: 'Yearly Sales (${_dateFrom?.year})',
            			sales: _results,
            			pdfGenerator: () async {
             			final pdf = PdfHelper.generateYearlySalesPdf(
               			monthlyTotals: _monthlyTotals,
                		monthlyInvoices: _monthlyInvoices,
                 		totalInvoices: _totalInvoices,
                		totalSales: _totalSales,
                		year: _dateFrom?.year ?? DateTime.now().year,
              		  );
               		 return await pdf.save();
            		  },
          		  );
         		 },
   			 icon: const Icon(Icons.email),
   			 label: const Text("Email"),
			  ),
			),




			Visibility(
  visible: GlobalData.PdfYN.toUpperCase() == 'YES', // ✅ hide if not YES
                          child: ElevatedButton.icon(
                            onPressed: _results.isEmpty
                                ? null
                                : () async {
                                    final pdf = PdfHelper.generateYearlySalesPdf(
                                      monthlyTotals: _monthlyTotals,
                                      monthlyInvoices: _monthlyInvoices,
                                      totalInvoices: _totalInvoices,
                                      totalSales: _totalSales,
                                      year: _dateFrom?.year ?? DateTime.now().year,
                                    );

                                    await Printing.sharePdf(
                                      bytes: await pdf.save(),
                                      filename: 'Yearly_Sales_Report.pdf',
                                    );
                                  },
                            icon: const Icon(Icons.picture_as_pdf),
                            label: const Text("Pdf"),
                          ),
),




Visibility(
  visible: GlobalData.ExcelYN.toUpperCase() == 'YES',
  child: ElevatedButton.icon(
    onPressed: _results.isEmpty ? null : _generateSalesYearlySummaryExcel,
    icon: const Icon(Icons.grid_on),
    label: const Text("Excel"),
  ),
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
                      const Text("Monthly Totals", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                            final displayMonth = DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));

                            return Card(
                              child: ListTile(
                                title: Text(displayMonth),
                                subtitle: Text("Invoices: $invoices"),
                                trailing: Text(
                                  NumberFormat('#,##0.00').format(total),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                onTap: () {
                                  final monthSales = _results.where((e) {
                                    final date = DateFormat('dd-MM-yyyy').parse(e['trandate']);
                                    return DateFormat('yyyy-MM').format(date) == monthKey;
                                  }).toList();

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => SalesMonthScreen(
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
                                title: const Text("Yearly Total", style: TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text("Total Invoices: $_totalInvoices"),
                                trailing: Text(
                                  NumberFormat('#,##0.00').format(_totalSales),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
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

class SalesMonthScreen extends StatelessWidget {
  final String monthKey;
  final List<dynamic> sales;
  const SalesMonthScreen({Key? key, required this.monthKey, required this.sales}) : super(key: key);


Future<void> _generateMonthlySalesExcel(BuildContext context) async {
  final url = Uri.parse('${ConfigManager.defaultBaseUrl}/api/Excel/GenerateExcel');

  // Excel headers
  final headers = ["Tran Code", "Tran Date", "Sold Name", "Amount"];

  // Data rows
  final rows = sales.map((item) {
    final amtStr = item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0';
    final amount = double.tryParse(amtStr) ?? 0.0;
    return [
      item['trancode'] ?? '',
      item['trandate'] ?? '',
      item['transoldname'] ?? '',
      amount
    ];
  }).toList();

  // Summary row
  double total = 0;
  for (var item in sales) {
    final amtStr = item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0';
    total += double.tryParse(amtStr) ?? 0.0;
  }

  final summaryRow = ["TOTAL", "", "", total];

  final displayMonth = DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));

  final body = jsonEncode({
    "title": "Monthly Sales Report ($displayMonth)",
    "headers": headers,
    "rows": rows,
    "summaryRow": summaryRow,
  });

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 200) {
      final bytes = response.bodyBytes;
      final fileName = 'Monthly_Sales_Report_$monthKey.xlsx';

      if (kIsWeb) {
        WebDownloadHelper.downloadExcel(bytes, fileName);
      } else {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(bytes);
        await OpenFilex.open(file.path);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to generate Excel (HTTP ${response.statusCode})')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error generating Excel: $e')),
    );
  }
}






  @override
  Widget build(BuildContext context) {
    final displayMonth = DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    return Scaffold(
      appBar: StandardAppBar(
        title: "Sales For - $displayMonth",
        actions: [
      

         
        ],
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
 			 label: const Text("Report"),
 			 onPressed: sales.isEmpty
    			  ? null
     			 : () {
      			    Navigator.push(
          			   context,
           			    MaterialPageRoute(
             			    builder: (_) => MonthlySalesReportScreen(
            			    monthKey: monthKey,
             			    sales: sales,
            			   ),
          			  ),
         			 );
      			  },
			),

	    Visibility(
	     visible: GlobalData.EmailYN.toUpperCase() == 'YES', // ✅ hide if not YES
               child: ElevatedButton.icon(
		  onPressed: () {
  		  EmailHelper.showEmailDialog(
    		  context,
 		     reportTitle: 'Monthly Sales (${displayMonth})',
    		  sales: sales,
    		  pdfGenerator: () async {
       		 final pdf = PdfHelper.generateMonthlySalesPdf(displayMonth, sales);
      		  return await pdf.save();
     		 },
   		 );
 		 },
                icon: const Icon(Icons.email),
                label: const Text("Email"),
               ),
              ),			


  
      		Visibility(
 		 visible: GlobalData.PdfYN.toUpperCase() == 'YES', // ✅ hide if not YES
                 child: ElevatedButton.icon(
                onPressed: sales.isEmpty
                    ? null
                    : () async {
                        final pdf = PdfHelper.generateMonthlySalesPdf(displayMonth, sales);
                        await Printing.sharePdf(
                          bytes: await pdf.save(),
                          filename: 'Sales_Report_$monthKey.pdf',
                        );
                      },
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text("Pdf"),
               ),
              ),

Visibility(
  visible: GlobalData.ExcelYN.toUpperCase() == 'YES',
  child: ElevatedButton.icon(
    onPressed: sales.isEmpty ? null : () => _generateMonthlySalesExcel(context),
    icon: const Icon(Icons.grid_on),
    label: const Text("Excel"),
  ),
),


            ],
          ),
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
 		   title: Text(item['trancode'] ?? ''),
  		  subtitle: Column(
    		  crossAxisAlignment: CrossAxisAlignment.start,
    		  children: [
    		    Text(item['trandate'] ?? ''),
     		   Text(item['transoldname'] ?? '-'),
    		  ],
   		 ),
  		  trailing: Text(
   		   NumberFormat('#,##0.00').format(amount),
   		   style: const TextStyle(fontWeight: FontWeight.bold),
  		  ),
  		  onTap: () {
    		  Navigator.push(
     		   context,
      		  MaterialPageRoute(
       		   builder: (_) => SalesDetailScreen(data: item),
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

class SalesDetailScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  const SalesDetailScreen({Key? key, required this.data}) : super(key: key);

  // 🧩 Reusable info card
  Widget _info(String label, String? value) {
    return Card(
      child: ListTile(
        title: Text(label),
        subtitle: Text(value ?? "-"),
      ),
    );
  }

  // 🧩 Function to generate Excel
  Future<void> _generateDetailExcel(BuildContext context) async {
    if (data.isEmpty) return;

    final url = Uri.parse('${ConfigManager.defaultBaseUrl}/api/Excel/GenerateExcel');

    final headers = ["Field", "Value"];
    final rows = data.entries
        .map((e) => [e.key, e.value?.toString() ?? ""])
        .toList();

    final title = "Sales Detail Report (${data['trancode'] ?? ''})";

    final body = jsonEncode({
      "title": title,
      "headers": headers,
      "rows": rows,
    });

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final fileName = 'Sales_Detail_${data['trancode'] ?? 'Report'}.xlsx';

        if (kIsWeb) {
          WebDownloadHelper.downloadExcel(bytes, fileName);
        } else {
          final dir = await getTemporaryDirectory();
          final file = File('${dir.path}/$fileName');
          await file.writeAsBytes(bytes);
          await OpenFilex.open(file.path);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Excel generated successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to generate Excel (HTTP ${response.statusCode})')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating Excel: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: StandardAppBar(
        title: "Sales Details For - ${data['trancode'] ?? ''}",
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔘 Button row
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                // 🟢 Report button (opens inline view, can link to another screen if you want)
                ElevatedButton.icon(
                  onPressed: data.isEmpty
                      ? null
                      : () {
 			    Navigator.push(
          		    context,
           		    MaterialPageRoute(
            		    builder: (_) => SalesDetailReportScreen(
              		    dateKey: data['trandate']?.toString() ?? '',
             		    sales: [data], // you can pass a list of multiple sales if available
            		      ),
           		     ),
         		 );
                        },
                  icon: const Icon(Icons.list_alt),
                  label: const Text("Report"),
                ),

                // ✉️ Email
                Visibility(
                  visible: GlobalData.EmailYN.toUpperCase() == 'YES',
                  child: ElevatedButton.icon(
                    onPressed: data.isEmpty
                        ? null
                        : () {
                            EmailHelper.showEmailDialog(
                              context,
                              reportTitle: 'Sales Detail (${data['trancode']})',
                              sales: [data],
                              pdfGenerator: () async {
                                final pdf = PdfHelper.generateDetailPdf(data);
                                return await pdf.save();
                              },
                            );
                          },
                    icon: const Icon(Icons.email),
                    label: const Text("Email"),
                  ),
                ),

                // 📄 PDF
                Visibility(
                  visible: GlobalData.PdfYN.toUpperCase() == 'YES',
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text("PDF"),
                    onPressed: data.isEmpty
                        ? null
                        : () async {
                            try {
                              final pdf = PdfHelper.generateDetailPdf(data);
                              await Printing.sharePdf(
                                bytes: await pdf.save(),
                                filename: 'Sales_Detail_${data['trancode'] ?? 'Report'}.pdf',
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error generating PDF: $e')),
                              );
                            }
                          },
                  ),
                ),

                // 📊 Excel
                Visibility(
                  visible: GlobalData.ExcelYN.toUpperCase() == 'YES',
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.grid_on),
                    label: const Text("Excel"),
                    onPressed: data.isEmpty
                        ? null
                        : () => _generateDetailExcel(context),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 📋 Detail info list
            Expanded(
              child: ListView(
                children: [
                  _info("Tran Code", data['trancode']),
                  _info("Tran Date", data['trandate']),
                  _info("Sold To", data['transoldto']),
                  _info("Sold Code", data['transoldcode']),
                  _info("Sold Name", data['transoldname']),
                  _info("Payment Type", data['tranpaymenttype']),
                  _info("Sold Type", data['transoldtype']),
                  _info("Amount", data['tranamt']?.toString()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



class YearlySalesReportScreen extends StatelessWidget {
  final Map<String, double> monthlyTotals;
  final Map<String, int> monthlyInvoices;
  final int totalInvoices;
  final double totalSales;
  final int year;

  const YearlySalesReportScreen({
    Key? key,
    required this.monthlyTotals,
    required this.monthlyInvoices,
    required this.totalInvoices,
    required this.totalSales,
    required this.year,
  }) : super(key: key);

  // 🧾 Build printable report (PDF in memory)
  Future<Uint8List> _buildPrintablePdf() async {
   final pdf = pw.Document();
    final numberFormat = NumberFormat('#,##0.00');
    final fontData = await rootBundle.load("assets/fonts/Roboto-Regular.ttf");
    final ttf = pw.Font.ttf(fontData);
    // ✅ Load Unicode fonts (Roboto)
    final fontRegular = pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Regular.ttf"));
    final fontBold = pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Bold.ttf"));

    pdf.addPage(
      pw.Page(
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  "Yearly Sales Report",
                  style: pw.TextStyle(font: ttf,
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Center(child: pw.Text("Year: $year")),
              pw.SizedBox(height: 16),

              // 🧩 Table Header
              pw.Container(
                color: PdfColors.grey300,
                padding: pw.EdgeInsets.symmetric(vertical: 8),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(
                        "Month",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        "Invoices",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(
                        "Total Sales",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

              // 🧩 Table Rows
              ...monthlyTotals.keys.map((monthKey) {
                final total = monthlyTotals[monthKey] ?? 0;
                final invoices = monthlyInvoices[monthKey] ?? 0;
                final displayMonth = DateFormat('MMMM yyyy')
                    .format(DateFormat('yyyy-MM').parse(monthKey));

                return pw.Container(
                  padding: pw.EdgeInsets.symmetric(vertical: 6),
                  decoration: pw.BoxDecoration(
                    border: pw.Border(
                      bottom: pw.BorderSide(color: PdfColors.grey),
                    ),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(flex: 3, child: pw.Text(displayMonth)),
                      pw.Expanded(flex: 2, child: pw.Text("$invoices")),
                      pw.Expanded(
                        flex: 3,
                        child: pw.Text(numberFormat.format(total)),
                      ),
                    ],
                  ),
                );
              }).toList(),

              pw.Divider(thickness: 2),

              // 🧮 Total
              pw.Container(
                color: PdfColors.blue50,
                padding: pw.EdgeInsets.symmetric(vertical: 8),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(
                        "Yearly Total",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        "$totalInvoices",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(
                        numberFormat.format(totalSales),
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save(); // Return PDF bytes
  }

  // 🖨️ Print using system dialog
  void _printReport() async {
    final pdfData = await _buildPrintablePdf();
    await Printing.layoutPdf(onLayout: (format) async => pdfData);
  }


  // 💬 Share via WhatsApp (or any sharing app)
  Future<void> _shareReport() async {
    final pdfData = await _buildPrintablePdf();

    // Save PDF temporarily
    final tempDir = await getTemporaryDirectory();
    final filePath = '${tempDir.path}/Yearly_Sales_Report_$year.pdf';
    final file = File(filePath);
    await file.writeAsBytes(pdfData);

    // Share using system share dialog
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/pdf')],
      text: '📊 Yearly Sales Report ($year)',
    );
  }


  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat('#,##0.00');

    return Scaffold(
      appBar: AppBar(
        title: Text("Yearly Sales Report - $year"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ Report Title
            Center(
              child: Text(
                "Yearly Sales Report",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                "Year: $year",
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 16),

            // 🖨️ Print + WhatsApp Buttons
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _printReport,
                  icon: const Icon(Icons.print),
                  label: const Text("Print"),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _shareReport,
                  icon: const Icon(FontAwesomeIcons.whatsapp, color: Colors.green),
                  label: const Text("Share via WhatsApp"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[100],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 🧩 Table Header
            Container(
              color: Colors.grey[300],
              padding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: const Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      "Month",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Invoices",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      "Total Sales",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            // 🧾 Table Rows
            ...monthlyTotals.keys.map((monthKey) {
              final total = monthlyTotals[monthKey] ?? 0;
              final invoices = monthlyInvoices[monthKey] ?? 0;
              final displayMonth = DateFormat('MMMM yyyy')
                  .format(DateFormat('yyyy-MM').parse(monthKey));

              return Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey)),
                ),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: Text(displayMonth)),
                    Expanded(flex: 2, child: Text("$invoices")),
                    Expanded(
                      flex: 3,
                      child: Text(numberFormat.format(total)),
                    ),
                  ],
                ),
              );
            }).toList(),

            const Divider(thickness: 2, height: 24),

            // 🧮 Yearly Total
            Container(
              padding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              color: Colors.blue[50],
              child: Row(
                children: [
                  const Expanded(
                    flex: 3,
                    child: Text(
                      "Yearly Total",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "$totalInvoices",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      numberFormat.format(totalSales),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MonthlySalesReportScreen extends StatelessWidget {
  final String monthKey;
  final List<dynamic> sales;

  const MonthlySalesReportScreen({
    Key? key,
    required this.monthKey,
    required this.sales,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final displayMonth =
        DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));

    double totalSales = 0;
    int totalInvoices = sales.length;

    for (var item in sales) {
      final amtStr = item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0';
      totalSales += double.tryParse(amtStr) ?? 0;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Monthly Sales Report - $displayMonth"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "Monthly Sales Report",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                "Month: $displayMonth",
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 16),

            // Table Header
            Container(
              color: Colors.grey[300],
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: const [
                  Expanded(flex: 3, child: Text("Tran Code", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text("Tran Date", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 4, child: Text("Sold Name", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text("Amount", style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),

            // Table Rows
            ...sales.map((item) {
              final code = item['trancode'] ?? '';
              final date = item['trandate'] ?? '';
              final soldName = item['transoldname'] ?? '';
              final amtStr = item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0';
              final amount = double.tryParse(amtStr) ?? 0;

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey)),
                ),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: Text(code)),
                    Expanded(flex: 3, child: Text(date)),
                    Expanded(flex: 4, child: Text(soldName)),
                    Expanded(flex: 3, child: Text(NumberFormat('#,##0.00').format(amount))),
                  ],
                ),
              );
            }).toList(),

            const Divider(thickness: 2, height: 24),

            // Total
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              color: Colors.blue[50],
              child: Row(
                children: [
                  const Expanded(flex: 3, child: Text("Total", style: TextStyle(fontWeight: FontWeight.bold))),
                  const Expanded(flex: 3, child: SizedBox()), // empty columns
                  Expanded(flex: 4, child: Text("Invoices: $totalInvoices", style: const TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text(NumberFormat('#,##0.00').format(totalSales), style: const TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SalesDetailReportScreen extends StatelessWidget {
  final String dateKey; // e.g. "02-01-2025" or "2025-01-02"
  final List<dynamic> sales;

  const SalesDetailReportScreen({
    Key? key,
    required this.dateKey,
    required this.sales,
  }) : super(key: key);

  // Helper to safely parse date in either YYYY-MM-DD or DD-MM-YYYY
  DateTime _parseDate(String input) {
    try {
      // Try ISO format first
      return DateTime.parse(input);
    } catch (_) {
      // Try DD-MM-YYYY
      final parts = input.split('-');
      if (parts.length == 3) {
        final day = int.tryParse(parts[0]);
        final month = int.tryParse(parts[1]);
        final year = int.tryParse(parts[2]);
        if (day != null && month != null && year != null) {
          return DateTime(year, month, day);
        }
      }
      // fallback to today if parsing fails
      return DateTime.now();
    }
  }

  @override
  Widget build(BuildContext context) {
    final parsedDate = _parseDate(dateKey);
    final displayDate = DateFormat('dd MMM yyyy').format(parsedDate);

    double totalSales = 0;
    int totalInvoices = sales.length;

    for (var item in sales) {
      final amtStr =
          item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0';
      totalSales += double.tryParse(amtStr) ?? 0;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Sales Detail Report - $displayDate"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "Sales Detail Report",
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                "Date: $displayDate",
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 16),

            // Table Header
            Container(
              color: Colors.grey[300],
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: const [
                  Expanded(
                      flex: 3,
                      child: Text("Tran Code",
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(
                      flex: 3,
                      child: Text("Customer",
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(
                      flex: 3,
                      child: Text("Sold Name",
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(
                      flex: 3,
                      child: Text("Amount",
                          style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),

            // Table Rows
            ...sales.map((item) {
              final code = item['trancode'] ?? '';
              final customer = item['custname'] ?? '';
              final soldName = item['transoldname'] ?? '';
              final amtStr =
                  item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0';
              final amount = double.tryParse(amtStr) ?? 0;

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey)),
                ),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: Text(code)),
                    Expanded(flex: 3, child: Text(customer)),
                    Expanded(flex: 3, child: Text(soldName)),
                    Expanded(flex: 3, child: Text(NumberFormat('#,##0.00').format(amount))),
                  ],
                ),
              );
            }).toList(),

            const Divider(thickness: 2, height: 24),

            // Total Summary
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              color: Colors.blue[50],
              child: Row(
                children: [
                  const Expanded(
                      flex: 3,
                      child: Text("Total",
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  const Expanded(flex: 3, child: SizedBox()),
                  Expanded(
                      flex: 3,
                      child: Text("Invoices: $totalInvoices",
                          style: const TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(
                    flex: 3,
                    child: Text(
                      NumberFormat('#,##0.00').format(totalSales),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


