import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'user_master_screen.dart';
import 'sales_enquiry_screen.dart';

import '../global_data.dart';

/// Placeholder Screens
class CompanyProfileSetupScreen extends StatelessWidget {
  const CompanyProfileSetupScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Company Profile Setup')),
        body: const Center(child: Text('Company Profile Setup Program')),
      );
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
class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              GlobalData.CompanyName,
              style: const TextStyle(fontSize: 13, color: Colors.red),
              overflow: TextOverflow.ellipsis,
            ),
            RichText(
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                children: [
                  const TextSpan(
                    text: 'Db [ ',
                    style: TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                  TextSpan(
                    text: GlobalData.DatabaseName,
                    style: const TextStyle(fontSize: 13, color: Colors.blue),
                  ),
                  const TextSpan(
                    text: ' ] User [ ',
                    style: TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                  TextSpan(
                    text: GlobalData.UserId,
                    style: const TextStyle(fontSize: 13, color: Colors.blue),
                  ),
                  const TextSpan(
                    text: ' ]',
                    style: TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                ],
              ),
            ),
            const Text(
              'System Main Menu',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
actions: [
IconButton(
  icon: const Icon(Icons.info, color: Colors.blue, size: 28),
  tooltip: "Customer Info",
  onPressed: () {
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
                      text: "${GlobalData.CompanyName}\n",
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                    ),
                    TextSpan(
                      text: "📄 Company Reg No: \n",
                    ),
                    TextSpan(
                      text: "📍 Address: \n     \n",
                    ),
                    TextSpan(
                      text: "📞 Tel:  | ✉️ Email: \n",
                    ),
                    TextSpan(
                      text: "🌐 Website: \n",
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
                          builder: (_) => const SalesYearSummaryScreen())); // your enquiry screen
                },
              ),
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 16),
                leading: const Icon(Icons.lock, color: Colors.deepPurple),
                title: const Text("User ID & Password",
                    style: TextStyle(fontSize: 14, color: Colors.black87)),
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const UserMasterScreen()));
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
