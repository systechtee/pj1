import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PrinterHelper {
  /// 🧾 Generic function to build and print any report
  static Future<void> printReport({
    // 🧾 Company Heading Info
    String? companyName,
    String? companyRegNo,
    String? companyAddress,
    String? companyContact,
    String? companyTaxNo,

    required String reportTitle1,
    required String reportTitle2,
    required String reportTitle3,
    required List<String> headers,
    required List<List<dynamic>> rows,
    bool showTotals = false,
    int? totalColumnIndex, // optional — column to total (e.g. "Total Amount")
  }) async {
    final pdf = pw.Document();
    final numberFormat = NumberFormat('#,##0.00');

    // Load fonts
    final fontRegular = pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Regular.ttf"));
    final fontBold = pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Bold.ttf"));

    // Calculate totals if needed
    double totalSum = 0;
    if (showTotals && totalColumnIndex != null) {
      for (var row in rows) {
        final val = row[totalColumnIndex];
        if (val is num) totalSum += val;
      }
    }

    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        build: (context) {
          return [
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text(reportTitle1, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                  if (reportTitle2 != null) pw.Text(reportTitle2, style: const pw.TextStyle(fontSize: 16)),
                  if (reportTitle3 != null) pw.Text(reportTitle3, style: const pw.TextStyle(fontSize: 16)),
                  pw.SizedBox(height: 12),
                ],
              ),
            ),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey),
              columnWidths: {
                for (int i = 0; i < headers.length; i++)
                  i: const pw.FlexColumnWidth(),
              },
              children: [
                // Header Row
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  children: headers
                      .map((h) => pw.Padding(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Text(h,
                                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                          ))
                      .toList(),
                ),
                // Data Rows
                ...rows.map((r) {
                  return pw.TableRow(
                    children: r.map((cell) {
                      final value = (cell is num)
                          ? numberFormat.format(cell)
                          : cell.toString();
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(value),
                      );
                    }).toList(),
                  );
                }),
                // Total Row
                if (showTotals && totalColumnIndex != null)
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                    children: List.generate(headers.length, (i) {
                      if (i == totalColumnIndex) {
                        return pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(
                            numberFormat.format(totalSum),
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        );
                      } else if (i == 0) {
                        return pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(
                            'TOTAL',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        );
                      } else {
                        return pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(''),
                        );
                      }
                    }),
                  ),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
}
