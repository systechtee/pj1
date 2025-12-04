import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config_manager.dart';


class ApiService {
 
  static Future<Map<String, dynamic>?> checkCompanyCode(String code) async {
    final SystechUrl = await ConfigManager.getBaseUrl();
  try {
      final response = await http.get(Uri.parse('$SystechUrl/api/companycode/$code'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      print("Error checking company code: $e");
      return null;
    }
  }

 
 static Future<Map<String, dynamic>?> checkUserId(
   String userId, String database, String companyCode) async {
   final CustomerUrl = await ConfigManager.getBaseUrl2(); 
   final url = Uri.parse("$CustomerUrl/api/User?account=$database&userCode=$userId");
  try {
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  } catch (e) {
    print("Error checking user ID: $e");
    return null;
  }
 }

 static Future<Map<String, dynamic>?> checkBranchCode(
    String database, String branchCode) async {
   final CustomerUrl = await ConfigManager.getBaseUrl2(); 
   final url = Uri.parse("$CustomerUrl/api/Branchcode?account=$database&branchCode=$branchCode");
  try {
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  } catch (e) {
    print("Error checking Branch Code: $e");
    return null;
  }
 }

}
