// lib/widgets/report_action_buttons.dart
import 'package:flutter/material.dart';
import '../global_data.dart';

class ReportActionButtons extends StatelessWidget {
  final VoidCallback? onGeneratePrinter;
  final VoidCallback? onGenerateEmail;
  final VoidCallback? onGeneratePdf;
  final VoidCallback? onGenerateExcel;

  const ReportActionButtons({
    Key? key,
     this.onGeneratePrinter,
     this.onGenerateEmail,
     this.onGeneratePdf,
     this.onGenerateExcel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        spacing: 12, // horizontal spacing between buttons
        runSpacing: 10, // vertical spacing when wrapped to next line
        alignment: WrapAlignment.center,
        children: [

         Visibility(
          visible: GlobalData.ReportYN.toUpperCase() == 'YES',
          child: ElevatedButton.icon(
          icon: const Icon(Icons.print),
          label: const Text("Printer"),
          onPressed: onGeneratePrinter,
          ),
         ),

         Visibility(
          visible: GlobalData.EmailYN.toUpperCase() == 'YES',
          child: ElevatedButton.icon(
          icon: const Icon(Icons.email),
          label: const Text("Email"),
          onPressed: onGenerateEmail,
          ),
         ), 
     
         Visibility(
          visible: GlobalData.PdfYN.toUpperCase() == 'YES',
          child: ElevatedButton.icon(
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text("PDF"),
          onPressed: onGeneratePdf,
          ),
         ), 
     
         Visibility(
          visible: GlobalData.ExcelYN.toUpperCase() == 'YES',
          child: ElevatedButton.icon(
          icon: const Icon(Icons.grid_on),
          label: const Text("Excel"),
          onPressed: onGenerateExcel,
          ),
         ),      

        ],
      ),
    );
  }
}
