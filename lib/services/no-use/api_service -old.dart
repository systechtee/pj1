import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config_manager.dart';
import '../global_data.dart';

class ApiService {
  //static const String baseUrl = "http://systech.my:5129";
  static Future<Map<String, dynamic>> login(String compid,String compname, String userid, String username, String password) async {
    final baseUrl = await ConfigManager.getBaseUrl();
     try {
      final response = await http.post(
        Uri.parse('$baseUrl/Auth/login'), // fixed endpoint
        body: {
          'compid': compid,
          'compname': compname,
          'userid': userid,
          'username': username,
          'password': password,
        },
      );
      print('Status Code: ${response.statusCode}');
      print('Raw response: ${response.body}');
      if (response.body.isEmpty) {
        return {
          'success': false,
          'message': 'Empty response from server'
        };
      }
      return json.decode(response.body);
    } catch (e) {
      print("Exception in login: $e");
      return {'success': false, 'message': 'Error: $e'};
    }
  }


  //static const String baseUrl = "http://systech.my:5129/api";
  
  static Future<Map<String, dynamic>?> checkCompanyCode(String code) async {
   //final baseUrl = await ConfigManager.getBaseUrl();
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

   //Uri.parse('http://systech.my:5129/api/user/$companyCode/$database/$userId'),
   // Uri.parse('http://systech.my:5129/api/User?account=mms-systech'),
 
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

  static Future<List<Map<String, String>>> getCompanies() async {
    final baseUrl = await ConfigManager.getBaseUrl();
    final response = await http.get(Uri.parse("$baseUrl/api/company"));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data
          .map((e) => {
                "code": e["code"].toString(),
                "name": e["name"].toString(),
              })
          .toList();
    } else {
      throw Exception("Failed to load company list");
    }
  }


  static Future<Map<String, dynamic>> verifyCode(String email, String code) async {
    final baseUrl = await ConfigManager.getBaseUrl();
     try {
      final response = await http.post(
        Uri.parse('$baseUrl/Auth/verify-code'), // fixed endpoint
        body: {
          'email': email,
          'code': code,
        },
      );
      print('Status Code: ${response.statusCode}');
      print('Raw response: ${response.body}');
      if (response.body.isEmpty) {
        return {
          'success': false,
          'message': 'Empty response from server'
        };
      }
      return json.decode(response.body);
    } catch (e) {
      print("Exception in verifyCode: $e");
      return {'success': false, 'message': 'Error: $e'};
    }
  }

 static Future<Map<String, dynamic>> SendEmail(String email) async {
  final baseUrl = await ConfigManager.getBaseUrl();
   try {
    final response = await http.post(
      Uri.parse('$baseUrl/Auth/sendemail'), // fixed endpoint
       body: {
          'email': email,
         
        },
      );
      print('Status Code: ${response.statusCode}');
      print('Raw response: ${response.body}');
      if (response.body.isEmpty) {
        return {
          'success': false,
          'message': 'Empty response from server'
        };
      }
      return json.decode(response.body);
  } catch (e) {
    return {"success": false, "message": e.toString()};
  }
 }


}
