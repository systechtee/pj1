import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import '../utils/report_helper.dart';
import '../utils/pdf_helper.dart';
import '../widgets/report_action_buttons.dart'; // 👈 import this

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

  // report
  void _generateReport() {
    final headers = ['Month', 'Invoices', 'Total Sales'];

    // Prepare row data dynamically from your monthlyTotals
    final rows = monthlyTotals.keys.map((monthKey) {
      final total = monthlyTotals[monthKey] ?? 0;
      final invoices = monthlyInvoices[monthKey] ?? 0;
      final displayMonth =
          DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
      return [displayMonth, invoices, total];
    }).toList();

    // Call the reusable report function
    ReportHelper.printReport(
      reportTitle1: 'Yearly Sales Report',
      reportTitle2: 'Year: $year',
      reportTitle3:
          'Generated on ${DateFormat('dd MMM yyyy').format(DateTime.now())}',
      headers: headers,
      rows: rows,
      showTotals: true,
      totalColumnIndex: 2, // column index of "Total Sales"
    );
  }

 // pdf
 void _generatePdf(BuildContext context) async {
  final headers = ['Month', 'Invoices', 'Total Sales'];

  final rows = monthlyTotals.keys.map((monthKey) {
    final total = monthlyTotals[monthKey] ?? 0;
    final invoices = monthlyInvoices[monthKey] ?? 0;
    final displayMonth =
        DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));
    return [
    displayMonth,               // Month
    invoices.toInt(),           // Convert to integer
    total                        // Total Sales
  ];

  }).toList();

  final filePath = await PdfHelper.generateReportPdf(
  fileName: 'Yearly_Sales_Report_$year',
  reportTitle1: 'Yearly Sales Report',
  reportTitle2: 'Year: $year',
  reportTitle3: 'Generated on ${DateFormat('dd MMM yyyy').format(DateTime.now())}',
  headers: headers,
  rows: rows,
  showTotals: true,
  totalColumnIndexes: [1, 2], // 👈 totals for both invoices & sales
  columnAlignments: [
    pw.Alignment.topLeft,    // Month
    pw.Alignment.center,     // Invoices
    pw.Alignment.topRight,   // Total Sales
  ],
  columnFormats: [
    'string',  // Month
    'int',     // Invoices
    'decimal', // Total Sales
  ],
  columnWidths: [100, 60, 100], // 👈 Widths in PDF points (1 point ≈ 1/72 inch)
 );

  // Optional: show success message
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('PDF saved: $filePath')),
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
            Center(child: Text("Year: $year")),
            const SizedBox(height: 16),

           // ✅ Reusable Button Row
            ReportActionButtons(
              onPrintReport: _generateReport,
              onGeneratePdf: () => _generatePdf(context),
            ),






            const SizedBox(height: 16),

            // 🧾 Display report data (table view)
            Container(
              color: Colors.grey[300],
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: const Row(
                children: [
                  Expanded(flex: 3, child: Text('Month', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text('Invoices', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text('Total Sales', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),

            // Dynamic data rows
            ...monthlyTotals.keys.map((monthKey) {
              final total = monthlyTotals[monthKey] ?? 0;
              final invoices = monthlyInvoices[monthKey] ?? 0;
              final displayMonth =
                  DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(monthKey));

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey)),
                ),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: Text(displayMonth)),
                    Expanded(flex: 2, child: Text('$invoices')),
                    Expanded(flex: 3, child: Text(numberFormat.format(total))),
                  ],
                ),
              );
            }),

            const Divider(thickness: 2, height: 24),

            // Total row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              color: Colors.blue[50],
              child: Row(
                children: [
                  const Expanded(flex: 3, child: Text('Yearly Total', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text('$totalInvoices', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text(numberFormat.format(totalSales), style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
