import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:printing/printing.dart';
import '../global_data.dart';
import '../config_manager.dart';
import '../utils/pdf_helper.dart';

class EmailHelper {
  /// Show popup to ask for recipient, then send email
  static void showEmailDialog(
    BuildContext context, {
    required String reportTitle,
    required List<dynamic> sales,
    required Future<Uint8List> Function() pdfGenerator, // function that returns pdf bytes
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Send $reportTitle Report'),
        content: TextField(
          controller: GlobalData.emailController,
          decoration: const InputDecoration(
            labelText: 'Recipient Email',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.email_outlined),
          ),
          keyboardType: TextInputType.emailAddress,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.send),
            label: const Text('Send'),
            onPressed: () async {
              Navigator.pop(ctx); // close dialog
              final email = GlobalData.emailController.text.trim();
              if (email.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a recipient email.')),
                );
                return;
              }

              final pdfBytes = await pdfGenerator();
              await sendEmailWithPdf(context, email, reportTitle, pdfBytes);
            },
          ),
        ],
      ),
    );
  }

  /// Core logic: encode PDF and send via API
  static Future<void> sendEmailWithPdf(
      BuildContext context, String to, String reportTitle, Uint8List pdfBytes) async {
    try {
      final pdfBase64 = base64Encode(pdfBytes);

      final uri = Uri.parse('${ConfigManager.defaultBaseUrl}/api/sendReportEmail');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'to': to,
          'subject': ' $reportTitle',
          'body': 'Attached is your report for $reportTitle.',
          'attachmentBase64': pdfBase64,
          'filename': '$reportTitle.pdf',
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Email sent successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Server error: ${response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending email: $e')),
      );
    }
  }
}
