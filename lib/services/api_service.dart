import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static String baseUrl = "http://localhost:8080/api";

  static Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> reqBody,
    Map<String, String> headers,
  ) async {
    final uri = Uri.parse("$baseUrl$path");
    final res = await http.post(
      uri,
      headers: headers,
      body: jsonEncode(reqBody),
    );

    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> get(
    String path,
    Map<String, String> headers,
  ) async {
    final uri = Uri.parse("$baseUrl$path");
    final res = await http.get(uri, headers: headers);

    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> delete(
    String path,
    Map<String, String> headers,
  ) async {
    final uri = Uri.parse("$baseUrl$path");
    final res = await http.delete(uri, headers: headers);

    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> reqBody,
    Map<String, String> headers,
  ) async {
    final uri = Uri.parse("$baseUrl$path");
    final res = await http.put(
      uri,
      headers: headers,
      body: jsonEncode(reqBody),
    );

    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> patch(
    String path,
    Map<String, dynamic> reqBody,
    Map<String, String> headers,
  ) async {
    final uri = Uri.parse("$baseUrl$path");
    final res = await http.patch(
      uri,
      headers: headers,
      body: jsonEncode(reqBody),
    );

    return jsonDecode(res.body);
  }
}
