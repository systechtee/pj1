import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> downloadExcelFromServer(int year, Map<String, double> monthlyTotals, Map<String,int> monthlyInvoices,
    int totalInvoices, double totalSales, List<dynamic> results) async {

  final url = Uri.parse('https://yourserver/api/SalesReport/GenerateExcel');

  final body = jsonEncode({
    "year": year,
    "monthlyTotals": monthlyTotals,
    "monthlyInvoices": monthlyInvoices,
    "totalInvoices": totalInvoices,
    "totalSales": totalSales,
    "results": results,
  });

  final res = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: body,
  );

  if (res.statusCode == 200) {
    final bytes = res.bodyBytes;
    final fileName = 'Yearly_Sales_Report_$year.xlsx';

    // ✅ Uses platform-specific helper
    await WebDownloadHelper.downloadExcel(bytes, fileName);
  } else {
    throw Exception('Failed to generate Excel (HTTP ${res.statusCode})');
  }
}
