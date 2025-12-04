import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'user_master_screen.dart';
import 'ots_0_sales_enquiry_screen.dart';
import 'vcs_0_sales_enquiry_screen.dart';
import 'vds_0_sales_enquiry_screen.dart';
import 'hprcp_0_sales_enquiry_screen.dart';
import 'hpagrm_0_sales_enquiry_screen.dart';
import 'sp_0_balance_enquiry_screen.dart';
import 'vh_0_balance_enquiry_screen.dart';
import '../services/api_service.dart';
import '../global_data.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data'; // 👈 must be first
import '../widgets/standard_appbar.dart';
import '../utils/display_program_name.dart';  // adjust path according to your folder structure
import '../utils/DeviceInfoHelper.dart';  // DeviceInfoHelper
import '../utils/msgbox.dart'; // 👈 import your utility
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

  String branchCode = 'HQ';
   String branchName = '';
   String branchAdd1 = '';
   String branchAdd2 = '';
   String branchAdd3 = '';
   String branchAdd4 = '';
   String branchPostcode = '';
   String branchCity = '';
   String branchState = '';
   String branchCountry = '';
   String branchTelno = '';
   String branchFaxno = '';
   String branchHpno = '';
   String branchContactperson = '';
   String branchEmail = '';
   String branchWebsite = '';
   String branchCompregno = '';
   String branchGstno = '';
   String branchSstno = '';

class MainMenu extends StatefulWidget {
  const MainMenu({Key? key}) : super(key: key);
  @override
  State<MainMenu> createState() => _MainMenuState();
}
class _MainMenuState extends State<MainMenu> {
  bool isLoading = false;
  String error = '';

// get company info from branch code "hq" AND ASSIGN INTO GLOBAL DATA
  Future<void> _getBranchInfo() async {
    final code = "HQ";
    if (code.isEmpty) return;
    setState(() {
      isLoading = true;
      error = '';
    });
    final result = await ApiService.checkBranchCode(GlobalData.DatabaseName,code);
    setState(() => isLoading = false);
    if (result == null || result['valid'] == false) {
      setState(() => error = 'Invalid branch code.');
      return;
    }
    setState(() {
      branchName = result['branchName'] ?? '';
      branchAdd1 = result['branchAdd1'] ?? '';
      branchAdd2 = result['branchAdd2'] ?? '';
      branchAdd3 = result['branchAdd3'] ?? '';
      branchPostcode = result['branchPostcode'] ?? '';
      branchCity = result['branchCity'] ?? '';
      branchState = result['branchState'] ?? '';
      branchCountry = result['branchCountry'] ?? '';
      branchTelno = result['branchTelno'] ?? '';
      branchFaxno = result['branchFaxno'] ?? '';
      branchHpno = result['branchHpno'] ?? '';
      branchContactperson = result['branchContactperson'] ?? '';
      branchEmail = result['branchEmail'] ?? '';
      branchWebsite = result['branchWebsite'] ?? '';
      branchCompregno = result['branchCompregno'] ?? '';
      branchGstno = result['branchGstno'] ?? '';
      branchSstno = result['branchSstno'] ?? '';
      // ✅ Clean combination without extra spaces
      branchAdd4 = [branchPostcode, branchCity, branchState, branchCountry]
      .where((e) => e.isNotEmpty)
      .join(' ');
     GlobalData.branchName = result['branchName'] ?? '';
     GlobalData.branchAdd1 = result['branchAdd1'] ?? '';
     GlobalData.branchAdd2 = result['branchAdd2'] ?? '';
     GlobalData.branchAdd3 = result['branchAdd3'] ?? '';
     GlobalData.branchPostcode = result['branchPostcode'] ?? '';
     GlobalData.branchCity = result['branchCity'] ?? '';
     GlobalData.branchState = result['branchState'] ?? '';
     GlobalData.branchCountry = result['branchCountry'] ?? '';
     GlobalData.branchTelno = result['branchTelno'] ?? '';
     GlobalData.branchFaxno = result['branchFaxno'] ?? '';
     GlobalData.branchHpno = result['branchHpno'] ?? '';
     GlobalData.branchContactperson = result['branchContactperson'] ?? '';
     GlobalData.branchEmail = result['branchEmail'] ?? '';
     GlobalData.branchWebsite = result['branchWebsite'] ?? '';
     GlobalData.branchCompregno = result['branchCompregno'] ?? '';
     GlobalData.branchGstno = result['branchGstno'] ?? '';
     GlobalData.branchSstno = result['branchSstno'] ?? '';
     GlobalData.branchAddress = [GlobalData.branchAdd1, GlobalData.branchAdd2, GlobalData.branchAdd3, GlobalData.branchPostcode, GlobalData.branchCity, GlobalData.branchState, GlobalData.branchCountry]
      .where((e) => e.isNotEmpty)
      .join(' ');
     GlobalData.branchTelfax = [
      if (GlobalData.branchTelno.isNotEmpty) 'Tel: ${GlobalData.branchTelno}',
      if (GlobalData.branchFaxno.isNotEmpty) 'Fax: ${GlobalData.branchFaxno}',
      if (GlobalData.branchEmail.isNotEmpty) 'Email: ${GlobalData.branchEmail}',
      if (GlobalData.branchWebsite.isNotEmpty) 'Website: ${GlobalData.branchWebsite}',
      ].join('  ');
     GlobalData.branchSstno = [
      if (GlobalData.branchSstno.isNotEmpty) 'Sst No : ${GlobalData.branchSstno}',
      ].join('  ');
    });
  }
	Future<void> _fetchCompanyLogo() async {
	  final url =
  	    '${GlobalData.SystechServer}/api/logo?company=${GlobalData.CompanyCode}&dbname=${GlobalData.DatabaseName}';
	  final response = await http.get(Uri.parse(url));

	  if (response.statusCode == 200) {
	    GlobalData.branchlogoBytes = response.bodyBytes; // store in global memory
	  } else {
  	  GlobalData.branchlogoBytes = null;
 	 }
	}

  @override

 void initState() {
  super.initState();
  _initializeData();
 }

 Future<void> _initializeData() async {
  await _getBranchInfo(); // 👈 this loads branch info and assigns to GlobalData
  await _fetchCompanyLogo(); // 👈 this loads branch LOGO
 }
  Widget build(BuildContext context) {
    return Scaffold(
    appBar: StandardAppBar(title: "System Main Menu", 
                            fileName: getCallerFileName().replaceAll('.dart', ''),

actions: [
IconButton(
  icon: const Icon(Icons.info, color: Colors.blue, size: 28),
  tooltip: "Company Info",
  onPressed: () async {
   // Step 1: Fetch company info before showing dialog
    await _getBranchInfo();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Company Info",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Center(
              child: SelectableText.rich(
                TextSpan(
                  children: [
                 
                    TextSpan(
                      text: "${branchName.isNotEmpty ? branchName : GlobalData.CompanyName}\n",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.red),
                    ),
                    TextSpan(
                      text: "📄 Company Reg No: ${branchCompregno.isNotEmpty ? branchCompregno : '-'}\n",
                    ),
		   if (branchAdd1.isNotEmpty)
                    TextSpan(
                      text: "📍 ${branchAdd1.isNotEmpty ? branchAdd1 : '-'}\n",
                    ),
		   if (branchAdd2.isNotEmpty)
                    TextSpan(
                      text: "  ${branchAdd2.isNotEmpty ? branchAdd2 : '-'}\n",
                    ),
		   if (branchAdd3.isNotEmpty)
                    TextSpan(
                      text: "  ${branchAdd3.isNotEmpty ? branchAdd3 : '-'}\n",
                    ),
		   if (branchAdd4.isNotEmpty)
                    TextSpan(
                      text: "  ${branchAdd4.isNotEmpty ? branchAdd4 : '-'}\n",
                    ),                    
                                      
                    TextSpan(
                      text: "📞 Tel: ${branchTelno.isNotEmpty ? branchTelno : '-'} | 📠 Fax: ${branchFaxno.isNotEmpty ? branchFaxno : '-'} | 📲 Mobile: ${branchHpno.isNotEmpty ? branchHpno : '-'}\n",
                    ),

 		   if (branchEmail.isNotEmpty || branchWebsite.isNotEmpty) 
                    TextSpan(
                      text: " ✉️ Email: ${branchEmail.isNotEmpty ? branchEmail : '-'} | 🌐 Website: ${branchWebsite.isNotEmpty ? branchWebsite : '-'}\n",
                    ),
		   
		   if (branchContactperson.isNotEmpty)
                    TextSpan(
                      text: " 👤 Contact:  ${branchContactperson.isNotEmpty ? branchContactperson : '-'}\n",
                    ),                    

                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  },
),
  IconButton(
    icon: const Icon(Icons.exit_to_app),
    tooltip: "Logout",
    onPressed: () {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    },
  ),
],
      ),

      body: ListView(
        // Sales enquiry
        children: [
          ExpansionTile(
            leading: const Icon(Icons.shopping_cart,color: Colors.orange),
            title: const Text("1. Sales Enquiry",style: TextStyle(fontWeight: FontWeight.normal,fontSize: 18,color: Colors.black),),
            children: [
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 16),
                leading: const Text("1.",style: TextStyle(fontSize: 16,fontWeight: FontWeight.normal,color: Colors.deepPurple,),),
                title: const Text("Other Sales Enquiry",style: TextStyle(fontSize: 16, color: Colors.deepPurple)),
                onTap: () {
                 Navigator.push(context,MaterialPageRoute(builder: (_) => const ots_0_sales_enquiry_screen()));
                },
              ),
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 16),
                leading: const Text("2.",style: TextStyle(fontSize: 16,fontWeight: FontWeight.normal,color: Colors.deepPurple,),),
                title: const Text("Vehicle Customer Sales Enquiry", style: TextStyle(fontSize: 16, color: Colors.deepPurple)),
                onTap: () {
                 Navigator.push(context,MaterialPageRoute(builder: (_) => const vcs_0_sales_enquiry_screen()));
                },
              ),
             ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 16),
                leading: const Text("3.",style: TextStyle(fontSize: 16,fontWeight: FontWeight.normal,color: Colors.deepPurple,),),
                title: const Text("Vehicle Dealer Sales Enquiry",style: TextStyle(fontSize: 16, color: Colors.deepPurple)),
                onTap: () {
                  Navigator.push(context,MaterialPageRoute(builder: (_) => const vds_0_sales_enquiry_screen()));
                },
              ),
             ],
            ),

          // STOCK enquiry MODULE
          ExpansionTile(
            leading:  Icon(FontAwesomeIcons.motorcycle,color: Colors.teal),
            title: const Text("2. Stock Balance Enquiry",style: TextStyle(fontWeight: FontWeight.normal,fontSize: 18,color: Colors.black),),
            children: [
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 16),
                leading: const Text("1.",style: TextStyle(fontSize: 16,fontWeight: FontWeight.normal,color: Colors.deepPurple,),),
                title: const Text("Sparepart Balance Enquiry",style: TextStyle(fontSize: 16, color: Colors.deepPurple)),
                onTap: () {
                 Navigator.push(context,MaterialPageRoute(builder: (_) => const sp_0_balance_enquiry_screen()));
                },
              ),

              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 16),
                leading: const Text("2.",style: TextStyle(fontSize: 16,fontWeight: FontWeight.normal,color: Colors.deepPurple,),),
                title: const Text("Vehicle Balance Enquiry",style: TextStyle(fontSize: 16, color: Colors.deepPurple)),
                onTap: () {
                 Navigator.push(context,MaterialPageRoute(builder: (_) => const vh_0_balance_enquiry_screen()));
                },
              ),

             ],
            ),

          // loan enquiry
          ExpansionTile(
            leading: const Icon(Icons.attach_money,color: Colors.deepPurple),
            title: const Text("3. Loan Enquiry",style: TextStyle(fontWeight: FontWeight.normal,fontSize: 18,color: Colors.black),),
            children: [

              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 16),
                leading: const Text("1.",style: TextStyle(fontSize: 16,fontWeight: FontWeight.normal,color: Colors.deepPurple,),),
                title: const Text("Loan Agreement Enquiry",style: TextStyle(fontSize: 16, color: Colors.deepPurple)),
                onTap: () {
                 Navigator.push(context,MaterialPageRoute(builder: (_) => const hpagrm_0_sales_enquiry_screen()));
                },
              ),

              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 16),
                leading: const Text("2.",style: TextStyle(fontSize: 16,fontWeight: FontWeight.normal,color: Colors.deepPurple,),),
                title: const Text("Loan Receipt Collection Enquiry",style: TextStyle(fontSize: 16, color: Colors.deepPurple)),
                onTap: () {
                 Navigator.push(context,MaterialPageRoute(builder: (_) => const hprcp_0_sales_enquiry_screen()));
                },
              ),

             ],
            ),

        ],
      ),
    );
  }
}
