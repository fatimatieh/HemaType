import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class MlApi {
  // ✅ IMPORTANT:
  // - Android Emulator: use http://10.0.2.2:8000
  // - Real phone: use http://YOUR_PC_IP:8000 (same Wi-Fi)
  // - iOS simulator: http://127.0.0.1:8000
  static const String baseUrl = "http://10.0.2.2:8000";

  static Future<Map<String, dynamic>> predict({
    required String imagePath,
    double conf = 0.25,
  }) async {
    final uri = Uri.parse("$baseUrl/predict?conf=$conf");

    final request = http.MultipartRequest("POST", uri);
    request.files.add(await http.MultipartFile.fromPath("file", imagePath));

    final streamed = await request.send();
    final resp = await http.Response.fromStream(streamed);

    if (resp.statusCode != 200) {
      throw Exception("Prediction failed (${resp.statusCode}): ${resp.body}");
    }

    final data = jsonDecode(resp.body) as Map<String, dynamic>;

    // Ensure types are safe
    final bloodType = (data["blood_type"] ?? "Unknown").toString();
    final confidenceRaw = data["confidence"];
    final confidence = (confidenceRaw is num) ? confidenceRaw.toDouble() : 0.0;

    final wellsRaw = data["agglutinated_wells"];
    final wells = (wellsRaw is List)
        ? wellsRaw.map((e) => e.toString()).toList()
        : <String>[];

    return {
      "bloodType": bloodType,
      "confidence": confidence,
      "agglutinatedWells": wells,
    };
  }
}
