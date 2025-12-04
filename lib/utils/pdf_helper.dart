// lib/utils/pdf_helper.dart
import 'dart:io' as io;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../global_data.dart';

class PdfHelper {
  /// Load TTF font from assets
  static Future<pw.Font> loadPdfFont(String path) async {
    final ttf = await rootBundle.load(path);
    return pw.Font.ttf(ttf);
  }

  /// Generates a PDF report and returns file path (or null on web)
  static Future<String?> generateReportPdf({
    required String fileName,
    required String reportTitle1,
    String? reportTitle2,
    String? reportTitle3,
    required List<String> reportSTitle,
    required List<String> headers,
    required List<List<dynamic>> rows,
    List<int>? totalColumnIndexes,
    bool showTotals = false,
    bool shareAfterGenerate = true,
    List<pw.Alignment>? columnAlignments,
    List<String>? columnFormats,
    List<double>? columnWidths,
    PdfPageFormat? pageFormat,
    required double defaultFontSize,
  }) async {
    final pdf = pw.Document();
    final numberFormat = NumberFormat('#,##0.00');

    // Load fonts
    final fontRegular = await loadPdfFont("assets/fonts/Roboto-Regular.ttf");
    final fontBold = await loadPdfFont("assets/fonts/Roboto-Bold.ttf");

    pw.TextStyle regular(double size) => pw.TextStyle(font: fontRegular, fontSize: size);
    pw.TextStyle bold(double size) => pw.TextStyle(font: fontBold, fontSize: size);

    // Calculate totals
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

    final format = pageFormat ?? PdfPageFormat.a4;

    // Build PDF
    pdf.addPage(
      pw.MultiPage(
        pageFormat: format,
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        build: (context) => [
          // Company Header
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
                          pw.Text(GlobalData.branchName, style: bold(12)),
                          if (GlobalData.branchCompregno.isNotEmpty) ...[
                            pw.SizedBox(width: 5),
                            pw.Text('(${GlobalData.branchCompregno})',
                                style: pw.TextStyle(font: fontRegular, fontSize: 8, fontStyle: pw.FontStyle.italic)),
                          ],
                        ],
                      ),
                      if (GlobalData.branchAddress.isNotEmpty) pw.Text(GlobalData.branchAddress, style: regular(8)),
                      if (GlobalData.branchTelfax.isNotEmpty) pw.Text(GlobalData.branchTelfax, style: regular(8)),
                      if (GlobalData.branchSstno.isNotEmpty)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(top: 4),
                          child: pw.Text(GlobalData.branchSstno, style: regular(8)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          pw.SizedBox(height: 10),

          // Report Titles
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(reportTitle1, style: bold(defaultFontSize)),
                if (reportTitle2 != null) pw.Text(reportTitle2, style: regular(defaultFontSize)),
                if (reportTitle3 != null) pw.Text(reportTitle3, style: regular(defaultFontSize)),
                pw.SizedBox(height: 12),
              ],
            ),
          ),
          // Report sub Titles
          pw.Align(
            alignment: pw.Alignment.topLeft,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,   // <-- Fix here!
              children: [
               if (reportSTitle.isNotEmpty)
                ...reportSTitle!.map(
                (line) => pw.Text(line, style: regular(defaultFontSize)),
                ),
                pw.SizedBox(height: 12),
              ],
            ),
          ),
          // Table
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey),
            columnWidths: {
              for (int i = 0; i < headers.length; i++)
                i: pw.FixedColumnWidth(
                  (columnWidths != null && i < columnWidths.length) ? columnWidths[i] : 60,
                ),
            },
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: headers
                    .map((h) => pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Center(child: pw.Text(h, style: bold(defaultFontSize))),
                        ))
                    .toList(),
              ),
              // Data rows
              ...rows.map((r) {
                return pw.TableRow(
                  children: r.asMap().entries.map((entry) {
                    final colIndex = entry.key;
                    final cell = entry.value;

                    final alignment = (columnAlignments != null && colIndex < columnAlignments.length)
                        ? columnAlignments[colIndex]
                        : pw.Alignment.centerLeft;

                    String value;
                    if (columnFormats != null && colIndex < columnFormats.length) {
                      switch (columnFormats[colIndex]) {
                        case 'int':
                          value = (cell is num) ? cell.toInt().toString() : cell.toString();
                          break;
                        case 'decimal':
                          value = (cell is num) ? numberFormat.format(cell) : cell.toString();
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
                        child: pw.Text(value, style: regular(defaultFontSize)),
                      ),
                    );
                  }).toList(),
                );
              }),
              // Totals row
              if (showTotals && totalColumnIndexes != null)
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                  children: List.generate(headers.length, (i) {
                    final alignment = (columnAlignments != null && i < columnAlignments.length)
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
                        child: pw.Align(alignment: alignment, child: pw.Text(totalValue, style: bold(defaultFontSize))),
                      );
                    } else if (i == 0) {
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Align(alignment: alignment, child: pw.Text('TOTAL', style: bold(defaultFontSize))),
                      );
                    } else {
                      return pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(''));
                    }
                  }),
                ),
            ],
          ),
        ],
      ),
    );

    // Save PDF
    final pdfBytes = await pdf.save();

    if (kIsWeb) {
      if (shareAfterGenerate && pdfBytes.isNotEmpty) {
        await Printing.sharePdf(bytes: pdfBytes, filename: '$fileName.pdf');
      }
      return '$fileName.pdf';
   
    //await Printing.sharePdf(bytes: pdfBytes, filename: 'YearlyReport.pdf');
    //ScaffoldMessenger.of(context).showSnackBar(
      //const SnackBar(content: Text('PDF generated — open the print/download dialog.')),
    //);
    } else {
      final outputDir = await getApplicationDocumentsDirectory();
      final filePathLocal = '${outputDir.path}/$fileName.pdf';
      final file = io.File(filePathLocal);
      await file.writeAsBytes(pdfBytes);

      if (shareAfterGenerate) {
        await Printing.sharePdf(bytes: pdfBytes, filename: '$fileName.pdf');
      }

      return filePathLocal;
    }
  }

   /// Generates a PDF report and returns bytes (Uint8List)
  /// Works for both Web and Desktop
  static Future<Uint8List> generateReportPdfBytes({
    required String reportTitle1,
    String? reportTitle2,
    String? reportTitle3,
    required List<String> reportSTitle,
    required List<String> headers,
    required List<List<dynamic>> rows,
    List<int>? totalColumnIndexes,
    bool showTotals = false,
    List<pw.Alignment>? columnAlignments,
    List<String>? columnFormats,
    List<double>? columnWidths,
    PdfPageFormat? pageFormat,
    required double defaultFontSize,
  }) async {
 final pdf = pw.Document();
    final numberFormat = NumberFormat('#,##0.00');

    // Load fonts
    final fontRegular = await loadPdfFont("assets/fonts/Roboto-Regular.ttf");
    final fontBold = await loadPdfFont("assets/fonts/Roboto-Bold.ttf");

    pw.TextStyle regular(double size) => pw.TextStyle(font: fontRegular, fontSize: size);
    pw.TextStyle bold(double size) => pw.TextStyle(font: fontBold, fontSize: size);

    // Calculate totals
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

    final format = pageFormat ?? PdfPageFormat.a4;

    // Build PDF
    pdf.addPage(
      pw.MultiPage(
        pageFormat: format,
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        build: (context) => [
          // Company Header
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
                          pw.Text(GlobalData.branchName, style: bold(12)),
                          if (GlobalData.branchCompregno.isNotEmpty) ...[
                            pw.SizedBox(width: 5),
                            pw.Text('(${GlobalData.branchCompregno})',
                                style: pw.TextStyle(font: fontRegular, fontSize: 8, fontStyle: pw.FontStyle.italic)),
                          ],
                        ],
                      ),
                      if (GlobalData.branchAddress.isNotEmpty) pw.Text(GlobalData.branchAddress, style: regular(8)),
                      if (GlobalData.branchTelfax.isNotEmpty) pw.Text(GlobalData.branchTelfax, style: regular(8)),
                      if (GlobalData.branchSstno.isNotEmpty)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(top: 4),
                          child: pw.Text(GlobalData.branchSstno, style: regular(8)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          pw.SizedBox(height: 10),

          // Report Titles
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(reportTitle1, style: bold(defaultFontSize)),
                if (reportTitle2 != null) pw.Text(reportTitle2, style: regular(defaultFontSize)),
                if (reportTitle3 != null) pw.Text(reportTitle3, style: regular(defaultFontSize)),
                pw.SizedBox(height: 12),
              ],
            ),
          ),


         // Report sub Titles
          pw.Align(
            alignment: pw.Alignment.topLeft,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,   // <-- Fix here!
              children: [
               if (reportSTitle.isNotEmpty)
                ...reportSTitle!.map(
                (line) => pw.Text(line, style: regular(defaultFontSize)),
                ),
                pw.SizedBox(height: 12),
              ],
            ),
          ),

          // Table
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey),
            columnWidths: {
              for (int i = 0; i < headers.length; i++)
                i: pw.FixedColumnWidth(
                  (columnWidths != null && i < columnWidths.length) ? columnWidths[i] : 60,
                ),
            },
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: headers
                    .map((h) => pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Center(child: pw.Text(h, style: bold(defaultFontSize))),
                        ))
                    .toList(),
              ),
              // Data rows
              ...rows.map((r) {
                return pw.TableRow(
                  children: r.asMap().entries.map((entry) {
                    final colIndex = entry.key;
                    final cell = entry.value;

                    final alignment = (columnAlignments != null && colIndex < columnAlignments.length)
                        ? columnAlignments[colIndex]
                        : pw.Alignment.centerLeft;

                    String value;
                    if (columnFormats != null && colIndex < columnFormats.length) {
                      switch (columnFormats[colIndex]) {
                        case 'int':
                          value = (cell is num) ? cell.toInt().toString() : cell.toString();
                          break;
                        case 'decimal':
                          value = (cell is num) ? numberFormat.format(cell) : cell.toString();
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
                        child: pw.Text(value, style: regular(defaultFontSize)),
                      ),
                    );
                  }).toList(),
                );
              }),

              // Totals row
              if (showTotals && totalColumnIndexes != null)
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                  children: List.generate(headers.length, (i) {
                    final alignment = (columnAlignments != null && i < columnAlignments.length)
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
                        child: pw.Align(alignment: alignment, child: pw.Text(totalValue, style: bold(defaultFontSize))),
                      );
                    } else if (i == 0) {
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Align(alignment: alignment, child: pw.Text('TOTAL', style: bold(defaultFontSize))),
                      );
                    } else {
                      return pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(''));
                    }
                  }),
                ),
            ],
          ),
        ],
      ),
    );

    return pdf.save(); // ✅ Returns Uint8List directly, no file I/O
  }


}
