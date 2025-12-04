import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart'; // ✅ add this line

class PdfHelper222 {

  // Generate PDF for yearly sales
  static pw.Document generateYearlySalesPdf({
    required Map<String, double> monthlyTotals,
    required Map<String, int> monthlyInvoices,
    required int totalInvoices,
    required double totalSales,
    required int year,
  }) {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Yearly Sales Report - $year', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 16),
            pw.Table.fromTextArray(
              headers: ['Month', 'Invoices', 'Total Amount'],
              data: [
                ...monthlyTotals.entries.map((e) {
                  final invoices = monthlyInvoices[e.key] ?? 0;
                  final monthName = DateTime.parse("${e.key}-01").month;
                  return [e.key , invoices.toString(), e.value.toStringAsFixed(2)];
                }),
                ['Yearly Total', totalInvoices.toString(), totalSales.toStringAsFixed(2)],
              ],
            ),
          ],
        ),
      ),
    );

    return pdf;
  }



 // 🔹 New: Monthly sales PDF generator
  static pw.Document generateMonthlySalesPdf(String monthName, List<dynamic> sales) {
    final pdf = pw.Document();

    // Handle empty list
    if (sales.isEmpty) {
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) => pw.Center(
            child: pw.Text(
              "No sales data available for $monthName.",
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ),
      );
      return pdf;
    }

    // Compute total
    final total = sales.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(
                  item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
              0),
    );

    // Convert sales to a clean List<List<String>>
    final dataRows = sales.map<List<String>>((item) {
      final code = item['trancode']?.toString() ?? '';
      final date = item['trandate']?.toString() ?? '';
      final name = item['transoldname']?.toString() ?? '';
      final amt = NumberFormat('#,##0.00').format(
        double.tryParse(
                item['tranamt']?.toString().replaceAll(',', '').trim() ?? '0') ??
            0,
      );
      return [code, date, name, amt];
    }).toList();

    // Add page
    pdf.addPage(
      pw.MultiPage( // ✅ Use MultiPage instead of Page so large tables render properly
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text(
            "Monthly Sales Report",
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            "For: $monthName",
            style: const pw.TextStyle(fontSize: 14),
          ),
          pw.SizedBox(height: 16),
          pw.Table.fromTextArray(
            headers: ["Code", "Date", "Customer", "Amount (RM)"],
            data: dataRows,
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.centerLeft,
            cellStyle: const pw.TextStyle(fontSize: 8),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.grey300,
            ),
            border: pw.TableBorder.all(color: PdfColors.grey700, width: 0.5),
          ),
          pw.SizedBox(height: 20),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              "Total Sales: RM ${NumberFormat('#,##0.00').format(total)}",
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    return pdf;
  }


 static pw.Document generateSalesDetailPdf(Map<String, dynamic> data) {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Padding(
          padding: const pw.EdgeInsets.all(16),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "Sales Detail Report",
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 16),
              ...data.entries.map(
                (e) => pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text("${e.key}:",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(e.value?.toString() ?? "-"),
                    pw.SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return pdf;
  }



  // Generate PDF for detail screen
  static pw.Document generateDetailPdf(Map<String, dynamic> data) {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Sales Detail Report', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 16),
            ...data.entries.map((e) => pw.Text('${e.key}: ${e.value ?? '-'}')),
          ],
        ),
      ),
    );

    return pdf;
  }




}
