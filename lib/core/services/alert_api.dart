//
// import 'dart:convert';
// import 'package:http/http.dart' as http;
//
// class AlertApi {
//   // ✅ Emulator uses 10.0.2.2 to reach your PC
//   static const String _baseUrl = "http://10.0.2.2:5000";
//
//   static Future<Map<String, dynamic>> sendBloodAlert({
//     required String bloodGroup,
//     required String city,
//   }) async {
//     final uri = Uri.parse("$_baseUrl/send-blood-alert");
//
//     final res = await http
//         .post(
//       uri,
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "bloodGroup": bloodGroup,
//         "city": city,
//       }),
//     )
//         .timeout(const Duration(seconds: 8)); // ✅ no infinite loading
//
//     if (res.statusCode != 200) {
//       throw Exception("Server error ${res.statusCode}: ${res.body}");
//     }
//
//     return jsonDecode(res.body) as Map<String, dynamic>;
//   }
// }
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';


class AlertApi {

  static const String _pcIp = "172.20.10.3";
  static const int _port = 5000;

  static String get _baseUrl {
    // Emulator uses 10.0.2.2 to reach the PC
    if (!kIsWeb && Platform.isAndroid) {

    }
    return "http://$_pcIp:$_port";
  }

  static String get _emulatorBaseUrl => "http://10.0.2.2:$_port";

  static Future<Map<String, dynamic>> sendBloodAlert({
    required String bloodGroup,
    required String city,
    bool forceEmulator = false,
  }) async {
    final url = forceEmulator ? _emulatorBaseUrl : _baseUrl;
    final uri = Uri.parse("$url/send-blood-alert");

    final res = await http
        .post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"bloodGroup": bloodGroup, "city": city}),
    )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode != 200) {
      throw Exception("Server error ${res.statusCode}: ${res.body}");
    }

    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}
