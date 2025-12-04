// lib/utils/printer_helper.dart
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../global_data.dart';

class PrinterHelper {
  /// 🖨️ Print a report with header, table, totals (like PDFHelper)
  static Future<void> printReport({
    required String reportTitle1,
    required String reportTitle2,
    required String reportTitle3,
    required List<String> headers,
    required List<List<dynamic>> rows,
    bool showTotals = true,
    List<int>? totalColumnIndexes,
    List<pw.Alignment>? columnAlignments,
    List<String>? columnFormats,
    List<double>? columnWidths,
    PdfPageFormat? pageFormat,
    required double defaultFontSize, // ✅ you’ll pass it from your screen
  }) async {
    final pdf = pw.Document();
    final numberFormat = NumberFormat('#,##0.00');

    // Load fonts
    final fontRegular =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Regular.ttf"));
    final fontBold =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Bold.ttf"));

    // Calculate totals if needed
    final totals = <int, double>{};
    if (showTotals && totalColumnIndexes != null) {
      for (var index in totalColumnIndexes) {
        totals[index] = 0;
        for (var row in rows) {
          final val = row[index];
          if (val is num) totals[index] = (totals[index] ?? 0) + val;
        }
      }
    }

    // Column widths
    final tableColumnWidths = {
      for (int i = 0; i < headers.length; i++)
        i: pw.FixedColumnWidth(
          (columnWidths != null && i < columnWidths.length)
              ? columnWidths[i]
              : 60,
        ),
    };

    final pageFmt = pageFormat ?? PdfPageFormat.a4.landscape;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: pageFmt,
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        build: (context) => [
          // 🏢 Company Header
          if (GlobalData.branchName.isNotEmpty)
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (GlobalData.branchlogoBytes != null)
                  pw.Container(
                    width: 80,
                    height: 80,
                    child: pw.Image(
                      pw.MemoryImage(GlobalData.branchlogoBytes!),
                      fit: pw.BoxFit.contain,
                    ),
                  ),
                pw.SizedBox(width: 10),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            GlobalData.branchName,
                            style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          if (GlobalData.branchCompregno.isNotEmpty) ...[
                            pw.SizedBox(width: 5),
                            pw.Text(
                              '(${GlobalData.branchCompregno})',
                              style: pw.TextStyle(
                                fontSize: 8,
                                fontStyle: pw.FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (GlobalData.branchAddress.isNotEmpty)
                        pw.Text(GlobalData.branchAddress,
                            style: const pw.TextStyle(fontSize: 8)),
                      if (GlobalData.branchTelfax.isNotEmpty)
                        pw.Text(GlobalData.branchTelfax,
                            style: const pw.TextStyle(fontSize: 8)),
                      if (GlobalData.branchSstno.isNotEmpty)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(top: 4),
                          child: pw.Text(GlobalData.branchSstno,
                              style: const pw.TextStyle(fontSize: 8)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          pw.SizedBox(height: 10),

          // 📋 Report Title
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(reportTitle1,
                    style: pw.TextStyle(
                        fontSize: 14, fontWeight: pw.FontWeight.bold)),
                pw.Text(reportTitle2,
                    style: const pw.TextStyle(fontSize: 12)),
                pw.Text(reportTitle3,
                    style: const pw.TextStyle(fontSize: 12)),
                pw.SizedBox(height: 12),
              ],
            ),
          ),

          // 📑 Table
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey),
            columnWidths: tableColumnWidths,
            children: [
              // Header Row
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: headers
                    .map(
                      (h) => pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Center(
                          child: pw.Text(h,
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 10)),
                        ),
                      ),
                    )
                    .toList(),
              ),

              // Data Rows
              ...rows.map((r) {
                return pw.TableRow(
                  children: r.asMap().entries.map((entry) {
                    final colIndex = entry.key;
                    final cell = entry.value;

                    final alignment = (columnAlignments != null &&
                            colIndex < columnAlignments.length)
                        ? columnAlignments[colIndex]
                        : pw.Alignment.centerLeft;

                    String value;
                    if (columnFormats != null && colIndex < columnFormats.length) {
                      switch (columnFormats[colIndex]) {
                        case 'int':
                          value =
                              (cell is num) ? cell.toInt().toString() : cell.toString();
                          break;
                        case 'decimal':
                          value =
                              (cell is num) ? numberFormat.format(cell) : cell.toString();
                          break;
                        default:
                          value = cell.toString();
                      }
                    } else {
                      value = cell.toString();
                    }

                    return pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Align(
                        alignment: alignment,
                        child: pw.Text(value,
                            style:  pw.TextStyle(fontSize: defaultFontSize)),
                      ),
                    );
                  }).toList(),
                );
              }),

              // Totals Row
              if (showTotals && totalColumnIndexes != null)
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                  children: List.generate(headers.length, (i) {
                    final alignment = (columnAlignments != null &&
                            i < columnAlignments.length)
                        ? columnAlignments[i]
                        : pw.Alignment.centerLeft;

                    if (totals.containsKey(i)) {
                      String totalValue;
                      if (columnFormats != null && i < columnFormats.length) {
                        switch (columnFormats[i]) {
                          case 'int':
                            totalValue = totals[i]!.toInt().toString();
                            break;
                          case 'decimal':
                            totalValue = numberFormat.format(totals[i]);
                            break;
                          default:
                            totalValue = totals[i].toString();
                        }
                      } else {
                        totalValue = numberFormat.format(totals[i]);
                      }

                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Align(
                          alignment: alignment,
                          child: pw.Text(totalValue,
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold, fontSize: defaultFontSize)),
                        ),
                      );
                    } else if (i == 0) {
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Align(
                          alignment: alignment,
                          child: pw.Text('TOTAL',
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold, fontSize: defaultFontSize)),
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
        ],
      ),
    );

    // 🖨️ Send to printer
    await Printing.layoutPdf(
     onLayout: (format) async => pdf.save(),
     usePrinterSettings: false, // ✅ Important: ignore printer default settings
     format: pageFormat ?? PdfPageFormat.a4, // ✅ use passed value or default portrait
    );
  }
}
