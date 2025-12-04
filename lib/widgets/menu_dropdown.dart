// lib/widgets/menu_dropdown.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../screens/login_screen.dart';
import '../screens/company_profile_screen.dart';
import '../screens/customer_master_screen.dart';

class MenuDropdown extends StatelessWidget {
  const MenuDropdown({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    return DropdownButton<String>(
      icon: const Icon(Icons.menu, color: Colors.white),
      underline: Container(), // no underline
      dropdownColor: Colors.blueAccent,
      items: <String>['Company Profile', 'Customer Master', 'Logout']
          .map((String choice) {
        return DropdownMenuItem<String>(
          value: choice,
          child: Text(choice, style: const TextStyle(color: Colors.white)),
        );
      }).toList(),
      onChanged: (String? newValue) {
        if (newValue == null) return;
        if (newValue == 'Logout') {
          userProvider.logout();
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        } else if (newValue == 'Company Profile') {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CompanyProfileScreen()),
          );
        } else if (newValue == 'Customer Master') {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CustomerMasterScreen()),
          );
        }
      },
      hint: const Icon(Icons.more_vert, color: Colors.white),
    );
  }
}
