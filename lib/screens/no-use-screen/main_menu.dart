import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'user_master_screen.dart';
import 'ots_0_sales_enquiry_screen.dart';
import '../services/api_service.dart';
import '../global_data.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data'; // 👈 must be first
import '../widgets/standard_appbar.dart';
import '../utils/display_program_name.dart';  // adjust path according to your folder structure
import '../utils/DeviceInfoHelper.dart';  // DeviceInfoHelper

/// Placeholder Screens
class PlatformShowScreen extends StatelessWidget {
  const PlatformShowScreen({super.key});
  @override
  Widget build(BuildContext context) {
  final platform = DeviceInfoHelper.platformName(context);
  final isMobile = DeviceInfoHelper.isMobile();
  final isWeb = DeviceInfoHelper.isWeb();
  final isDesktop = DeviceInfoHelper.isDesktop();

  return Scaffold(
    appBar: AppBar(title: Text('Platform Detection')),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Platform: $platform', style: const TextStyle(fontSize: 18)),
          Text('Is Web: $isWeb'),
          Text('Is Mobile: $isMobile'),
          Text('Is Desktop: $isDesktop'),
          Text('Is Tablet: ${DeviceInfoHelper.isTablet(context)}'),
        ],
      ),
    ),
  );
 }
}

class CompanyProfileReportScreen extends StatelessWidget {
  const CompanyProfileReportScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Company Profile Report')),
        body: const Center(child: Text('Company Profile Printing Report')),
      );
}

class UserIdReportScreen extends StatelessWidget {
  const UserIdReportScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('User ID Report')),
        body: const Center(child: Text('User ID Printing Report')),
      );
}

class CompanyListingScreen extends StatelessWidget {
  const CompanyListingScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Company Listing')),
        body: const Center(child: Text('Company Listing Report')),
      );
}

class UserIdListingScreen extends StatelessWidget {
  const UserIdListingScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('User ID Listing')),
        body: const Center(child: Text('User ID Listing Report')),
      );
}

/// Other modules (placeholders)
class MasterMaintenanceScreen extends StatelessWidget {
  const MasterMaintenanceScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Master Maintenance')),
        body: const Center(child: Text('Master Maintenance Screen')),
      );
}

class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Sales Module')),
        body: const Center(child: Text('Sales Module Screen')),
      );
}

class PurchaseScreen extends StatelessWidget {
  const PurchaseScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Purchase Module')),
        body: const Center(child: Text('Purchase Module Screen')),
      );
}

class EnquiryScreen extends StatelessWidget {
  const EnquiryScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Enquiry Module')),
        body: const Center(child: Text('Enquiry Module Screen')),
      );
}

class ReportingScreen extends StatelessWidget {
  const ReportingScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Reporting Module')),
        body: const Center(child: Text('Reporting Module Screen')),
      );
}

/// Your Main Menu

class MainMenu extends StatefulWidget {
  const MainMenu({Key? key}) : super(key: key);

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  bool isLoading = false;
  String error = '';
  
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





 // get company info from branch code "hq"
  Future<void> _getCompanyinfo() async {
    final code = "HQ";
    if (code.isEmpty) return;

    setState(() {
      isLoading = true;
      error = '';
      branchName = '';
      branchAdd1 = '';
      branchAdd2 = '';
      branchAdd3 = '';
      branchAdd4 = '';
      branchPostcode = '';
      branchCity = '';
      branchState = '';
      branchCountry = '';
      branchTelno = '';
      branchFaxno = '';
      branchHpno = '';
      branchContactperson = '';
      branchEmail = '';
      branchWebsite = '';
      branchCompregno = '';
      branchGstno = '';   
      branchSstno = '';   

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

    });
  }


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
    appBar: StandardAppBar(title: "Systemp Main Menu", 
                            fileName: getCallerFileName().replaceAll('.dart', ''),


actions: [
IconButton(
  icon: const Icon(Icons.info, color: Colors.blue, size: 28),
  tooltip: "Company Info",
  onPressed: () async {
   // Step 1: Fetch company info before showing dialog
    await _getCompanyinfo();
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
        children: [
          ExpansionTile(
            leading: const Icon(Icons.admin_panel_settings,
                color: Colors.deepPurple),
            title: const Text(
              "Sales Module",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.deepPurple),
            ),
            children: [
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 16),
                leading: const Icon(Icons.apartment, color: Colors.deepPurple),
                title: const Text("Other Sales Enquiry",
                    style: TextStyle(fontSize: 14, color: Colors.black87)),
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ots_0_sales_enquiry_screen())); // your enquiry screen
                },
              ),
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 16),
                leading: const Icon(Icons.lock, color: Colors.deepPurple),
                title: const Text("Plat Form Check",
                    style: TextStyle(fontSize: 14, color: Colors.black87)),
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const PlatformShowScreen()));
                },
              ),
              ExpansionTile(
                leading: const Icon(Icons.bar_chart, color: Colors.grey),
                title: const Text(
                  "Admin Reports",
                  style: TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500),
                ),
                children: [
                  ListTile(
                    contentPadding:
                        const EdgeInsets.only(left: 60, right: 16),
                    leading:
                        const Icon(Icons.description, color: Colors.deepPurple),
                    title: const Text("Company Profile Report",
                        style: TextStyle(fontSize: 13)),
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const CompanyProfileReportScreen()));
                    },
                  ),
                  ListTile(
                    contentPadding:
                        const EdgeInsets.only(left: 60, right: 16),
                    leading:
                        const Icon(Icons.people, color: Colors.deepPurple),
                    title: const Text("User ID Report",
                        style: TextStyle(fontSize: 13)),
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const UserIdReportScreen()));
                    },
                  ),
                  ExpansionTile(
                    leading: const Icon(Icons.list, color: Colors.blueGrey),
                    title: const Text("Admin Listing Reports",
                        style:
                            TextStyle(fontSize: 13, color: Colors.black87)),
                    children: [
                      ListTile(
                        contentPadding:
                            const EdgeInsets.only(left: 80, right: 16),
                        leading: const Icon(Icons.apartment,
                            color: Colors.deepPurple),
                        title: const Text("Company Listing",
                            style: TextStyle(fontSize: 12)),
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const CompanyListingScreen()));
                        },
                      ),
                      ListTile(
                        contentPadding:
                            const EdgeInsets.only(left: 80, right: 16),
                        leading: const Icon(Icons.person,
                            color: Colors.deepPurple),
                        title: const Text("User ID Listing",
                            style: TextStyle(fontSize: 12)),
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const UserIdListingScreen()));
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          ListTile(
            leading: const Icon(Icons.storage, color: Colors.orange),
            title: const Text("Master Maintenance"),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const MasterMaintenanceScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart, color: Colors.green),
            title: const Text("Sales"),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const SalesScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.receipt, color: Colors.teal),
            title: const Text("Purchase"),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PurchaseScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.search, color: Colors.blueAccent),
            title: const Text("Enquiry"),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const EnquiryScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart, color: Colors.redAccent),
            title: const Text("Reporting"),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ReportingScreen())),
          ),
        ],
      ),
    );
  }
}
