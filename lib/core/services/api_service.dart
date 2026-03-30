import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _apiPrefix = "/api";
  static String? _token;

  static String get baseUrl {
    // Current PC IP: 10.37.156.90
    // Emulator IP: 10.0.2.2

    if (kIsWeb) return "http://localhost/safedose/public$_apiPrefix";

    if (Platform.isAndroid) {
      // NOTE: Change this if using a physical device on different network
      // return "http://10.0.2.2/safedose/public$_apiPrefix"; // Emulator
      return "http://10.37.156.90/safedose/public$_apiPrefix"; // Physical Device / Current IP
    }

    return "http://localhost/safedose/public$_apiPrefix";
  }

  static String get storageUrl {
    if (kIsWeb) return "http://localhost/safedose/public/storage";
    if (Platform.isAndroid) {
      return "http://10.37.156.90/safedose/public/storage";
    }
    return "http://localhost/safedose/public/storage";
  }

  static void setToken(String token) {
    _token = token;
  }

  static void clearToken() {
    _token = null;
  }

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    try {
      if (kDebugMode) debugPrint("🚀 POST: $url");
      final response = await http.post(
        url,
        headers: _headers,
        body: json.encode(body),
      );
      if (kDebugMode)
        debugPrint("📥 RESPONSE [${response.statusCode}]: ${response.body}");
      return _handleResponse(response, endpoint);
    } catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> get(String endpoint, [Map<String, dynamic>? queryParams]) async {
    var uri = Uri.parse('$baseUrl/$endpoint');
    if (queryParams != null) {
      final stringParams = queryParams.map((key, value) => MapEntry(key, value.toString()));
      uri = uri.replace(queryParameters: stringParams);
    }
    
    try {
      if (kDebugMode) debugPrint("🚀 GET: $uri");
      final response = await http.get(uri, headers: _headers);
      return _handleResponse(response, endpoint);
    } catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> multipartPost(
    String endpoint,
    Map<String, String> fields,
    dynamic imageFile, // Can be File or XFile
  ) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    try {
      if (kDebugMode) debugPrint("🚀 MULTIPART POST: $url");
      var request = http.MultipartRequest('POST', url);
      request.headers.addAll({
        if (_token != null) 'Authorization': 'Bearer $_token',
        'Accept': 'application/json',
      });
      request.fields.addAll(fields);

      if (imageFile != null) {
        if (kIsWeb) {
          // For Web, use bytes from XFile
          final bytes = await imageFile.readAsBytes();
          request.files.add(http.MultipartFile.fromBytes(
            'image',
            bytes,
            filename: imageFile.name,
          ));
        } else {
          // For Mobile/Desktop, use path
          request.files.add(await http.MultipartFile.fromPath(
            'image',
            imageFile.path,
          ));
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      if (kDebugMode)
        debugPrint("📥 RESPONSE [${response.statusCode}]: ${response.body}");
      return _handleResponse(response, endpoint);
    } catch (e) {
      return _handleError(e);
    }
  }

  static Map<String, dynamic> _handleResponse(
      http.Response response, String endpoint) {
    if (kDebugMode) debugPrint("✅ [${response.statusCode}] $endpoint");

    try {
      final decoded = json.decode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {"success": true, "data": decoded};
      } else {
        return {
          "success": false,
          "message":
              decoded['message'] ?? "Server Error (${response.statusCode})",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Invalid JSON: ${response.body}",
      };
    }
  }

  static Map<String, dynamic> _handleError(dynamic e) {
    if (kDebugMode) debugPrint("❌ Error: $e");
    String message = "فشل الاتصال بالخادم";

    // Detailed error for debugging
    String detail = e.toString();
    if (detail.contains("SocketException")) {
      detail =
          "تأكد من تشغيل XAMPP ومن أن الهاتف والكمبيوتر على نفس الشبكة (أو استخدم IP الصحيح).";
    }

    return {"success": false, "message": "$message\n$detail"};
  }
}
