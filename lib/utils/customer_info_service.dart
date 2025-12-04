import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config_manager.dart';
import '../global_data.dart';

class CustomerInfoService {
  static final Map<String, String> _addressCache = {};
  static final Map<String, String> _telCache = {};

  /// 🧠 Fetch customer info from API and return address
  static Future<Map<String, String>> getCustomerInfo(String custCode, String soldTo) async {
    if (custCode.isEmpty) {
      return {'address': '', 'telno': ''};
    }

    // Return from cache if already fetched
    if (_addressCache.containsKey(custCode)) {
      return {
        'address': _addressCache[custCode] ?? '',
        'telno': _telCache[custCode] ?? '',
      };
    }

    final String apiBase = ConfigManager.defaultBaseUrl + "/api/CustInfo";
    final url = Uri.parse(
      "$apiBase"
      "?account=${GlobalData.DatabaseName}"
      "&custtype=$soldTo"
      "&custCode=$custCode",
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['valid'] == true) {
          final addr = data['address'] ?? '';
          final telNoCombine = [
            data['telno'],
            data['faxno'],
            data['hpno'],
            data['email']
          ].where((e) => e != null && e.toString().trim().isNotEmpty).join(', ');

          // Cache results
          _addressCache[custCode] = addr;
          _telCache[custCode] = telNoCombine;

          return {'address': addr, 'telno': telNoCombine};
        }
      }
    } catch (e) {
      debugPrint("Error fetching customer info for $custCode: $e");
    }

    return {'address': '', 'telno': ''};
  }

  /// Optionally clear cache (e.g., on logout)
  static void clearCache() {
    _addressCache.clear();
    _telCache.clear();
  }
}
