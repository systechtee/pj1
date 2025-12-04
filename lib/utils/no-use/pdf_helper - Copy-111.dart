// lib/utils/pdf_helper.dart
import 'dart:io' as io;

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../global_data.dart';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;




class PdfHelper {
  /// Generates a PDF report
  static Future<String?> generateReportPdf({
    required String fileName,
    required String reportTitle1,
    String? reportTitle2,
    String? reportTitle3,
    required List<String> headers,
    required List<List<dynamic>> rows,
    List<int>? totalColumnIndexes, // e.g. [1, 2]
    bool showTotals = false,
    bool shareAfterGenerate = true,
    List<pw.Alignment>? columnAlignments, // alignment per column
    List<String>? columnFormats, // 'string', 'int', 'decimal'
    List<double>? columnWidths, // 👈 add this line
    PdfPageFormat? pageFormat, // 👈 Add this
    required double defaultFontSize, // ✅ you’ll pass it from your screen

  }) async {
 
 Future<pw.Font> loadPdfFont(String path) async {
  final ttf = await rootBundle.load(path);
  return pw.Font.ttf(ttf);
 }


    final pdf = pw.Document();
    final numberFormat = NumberFormat('#,##0.00');
    final fontRegular = await loadPdfFont("assets/fonts/Roboto-Regular.ttf");
    final fontBold = await loadPdfFont("assets/fonts/Roboto-Bold.ttf");
 
    // Calculate totals for specified columns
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
	final tableColumnWidths = {
	  for (int i = 0; i < headers.length; i++)
	    i: pw.FixedColumnWidth(
 	     (columnWidths != null && i < columnWidths.length)
  	        ? columnWidths[i]
  	        : 80, // smaller default width
  	  ),
	};

	// sum all widths
	final totalTableWidth = tableColumnWidths.values
  	  .fold<double>(0, (sum, width) => sum + (width is pw.FixedColumnWidth ? width.width : 0));

	final pageWidth = 595.0;
	final pageMargin = 40.0 * 2; // left + right
	final usableWidth = pageWidth - pageMargin;

	// scale factor (max 1.0)
	final scale = (usableWidth / totalTableWidth).clamp(0.5, 1.0);

	// apply to font size
	//final defaultFontSize = 10.0 * scale;
	//final defaultFontSize = 7.0;

       final format = pageFormat ?? PdfPageFormat.a4; // Default to portrait if not provided


    pdf.addPage(
      pw.MultiPage(

        pageFormat: format, // 👈 use the format here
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
                        fontSize: 10, fontWeight: pw.FontWeight.bold)),
                if (reportTitle2 != null)
                  pw.Text(reportTitle2,
                      style: pw.TextStyle(fontSize: 10)),
                if (reportTitle3 != null)
                  pw.Text(reportTitle3,
                      style: pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 12),
              ],
            ),
          ),


// 📑 Table

pw.Table(
  border: pw.TableBorder.all(color: PdfColors.grey),
  columnWidths: {
    for (int i = 0; i < headers.length; i++)
      i: pw.FixedColumnWidth(
        (columnWidths != null && i < columnWidths.length)
            ? columnWidths[i]
            : 60, // 👈 default width for unspecified columns
      ),
  },



  children: [

              // 🧱 Header Row
              pw.TableRow(
                decoration:
                    const pw.BoxDecoration(color: PdfColors.grey300),
                children: headers
                    .map((h) => pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Center(
                            child: pw.Text(
                              h,
                              style: pw.TextStyle(fontSize: defaultFontSize, 
                                  fontWeight: pw.FontWeight.bold),
                            ),
                          ),
                        ))
                    .toList(),
              ),

              // 🧾 Data Rows
              ...rows.map((r) {
                return pw.TableRow(
                  children: r.asMap().entries.map((entry) {
                    final colIndex = entry.key;
                    final cell = entry.value;

                    // Determine alignment
                    final alignment = (columnAlignments != null &&
                            colIndex < columnAlignments.length)
                        ? columnAlignments[colIndex]
                        : pw.Alignment.centerLeft;

                    // Determine format
                    String value;
                    if (columnFormats != null &&
                        colIndex < columnFormats.length) {
                      switch (columnFormats[colIndex]) {
                        case 'int':
                          value = (cell is num)
                              ? cell.toInt().toString()
                              : cell.toString();
                          break;
                        case 'decimal':
                          value = (cell is num)
                              ? numberFormat.format(cell)
                              : cell.toString();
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
                       // pw.Text(reportTitle3,style: pw.TextStyle(fontSize: 10)),
                        child: pw.Text(value,style: pw.TextStyle(fontSize: defaultFontSize)),
                      ),
                    );
                  }).toList(),
                );
              }),

              // 🧮 Totals Row
              if (showTotals && totalColumnIndexes != null)
                pw.TableRow(
                  decoration:
                      const pw.BoxDecoration(color: PdfColors.blue50),
                  children: List.generate(headers.length, (i) {
                    final alignment = (columnAlignments != null &&
                            i < columnAlignments.length)
                        ? columnAlignments[i]
                        : pw.Alignment.centerLeft;

                    if (totals.containsKey(i)) {
                      // Format based on column format
                      String totalValue;
                      if (columnFormats != null &&
                          i < columnFormats.length) {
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
                          child: pw.Text(
                            totalValue,
                            style: pw.TextStyle(fontSize: defaultFontSize,
                                fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                      );
                    } else if (i == 0) {
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Align(
                          alignment: alignment,
                          child: pw.Text(
                            'TOTAL',
                            style: pw.TextStyle(fontSize: defaultFontSize,
                                fontWeight: pw.FontWeight.bold),
                          ),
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

   
    //final outputDir = await getApplicationDocumentsDirectory();
    //final filePath = '${outputDir.path}/$fileName.pdf';
    //final file = File(filePath);
    //final pdfBytes = await pdf.save();
    //await file.writeAsBytes(pdfBytes);
    //if (shareAfterGenerate) {
     // await Printing.sharePdf(bytes: pdfBytes, filename: '$fileName.pdf');
    //}
    //return filePath;

final pdfBytes = await pdf.save();

String? filePath;

if (kIsWeb) {
  // On Web → directly open print/download dialog
  if (shareAfterGenerate) {
    await Printing.sharePdf(bytes: pdfBytes, filename: '$fileName.pdf');
  }
  filePath = null; // no file path on Web
} else {
  // On Mobile/Desktop → save to filesystem
  final outputDir = await getApplicationDocumentsDirectory();
  final filePathLocal = '${outputDir.path}/$fileName.pdf';
  final file = io.File(filePathLocal);
  await file.writeAsBytes(pdfBytes);

  if (shareAfterGenerate) {
    await Printing.sharePdf(bytes: pdfBytes, filename: '$fileName.pdf');
  }

  filePath = filePathLocal;
}

return filePath;

  }


  /// Generates a PDF report and returns bytes for email
  static Future<Uint8List> generateReportPdfBytes({
    required String reportTitle1,
    String? reportTitle2,
    String? reportTitle3,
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

    final fontRegular =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Regular.ttf"));
    final fontBold =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Bold.ttf"));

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

    // --- Build the PDF (exactly same as your current method) ---
    pdf.addPage(
      pw.MultiPage(
        pageFormat: format,
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        build: (context) => [
          // Header + Branch Info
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

          // Report Titles
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(reportTitle1,
                    style: pw.TextStyle(
                        fontSize: 10, fontWeight: pw.FontWeight.bold)),
                if (reportTitle2 != null)
                  pw.Text(reportTitle2,
                      style: pw.TextStyle(fontSize: 10)),
                if (reportTitle3 != null)
                  pw.Text(reportTitle3,
                      style: pw.TextStyle(fontSize: 10)),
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
                  (columnWidths != null && i < columnWidths.length)
                      ? columnWidths[i]
                      : 60,
                ),
            },
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: headers
                    .map((h) => pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Center(
                            child: pw.Text(
                              h,
                              style: pw.TextStyle(
                                  fontSize: defaultFontSize,
                                  fontWeight: pw.FontWeight.bold),
                            ),
                          ),
                        ))
                    .toList(),
              ),
              // Data rows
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
                        child: pw.Text(value,
                            style: pw.TextStyle(fontSize: defaultFontSize)),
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
                          child: pw.Text(
                            totalValue,
                            style: pw.TextStyle(
                                fontSize: defaultFontSize,
                                fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                      );
                    } else if (i == 0) {
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Align(
                          alignment: alignment,
                          child: pw.Text(
                            'TOTAL',
                            style: pw.TextStyle(
                                fontSize: defaultFontSize,
                                fontWeight: pw.FontWeight.bold),
                          ),
                        ),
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

    // Return PDF bytes for email
    final pdfBytes = await pdf.save();
    return pdfBytes;
  }



}
