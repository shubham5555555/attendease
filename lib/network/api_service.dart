import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';


class ApiService {
  static String? _accessToken;

  static void setAccessToken(String token) => _accessToken = token;
  static void clearToken() => _accessToken = null;

  static Future<Map<String, dynamic>> get(String url, {Map<String, String>? params}) async {
     final uri = Uri.parse(url).replace(queryParameters: params);
     debugPrint('[API REQUEST] GET $uri');
     debugPrint('[API REQUEST] Headers: ${_headers()}');
     final response = await http.get(uri, headers: _headers());
     debugPrint('[API RESPONSE] Status: ${response.statusCode}');
     debugPrint('[API RESPONSE] Body: ${response.body}');
     return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> post(String url, Map<String, dynamic> body) async {
    debugPrint('[API REQUEST] POST $url');
    debugPrint('[API REQUEST] Headers: ${_headers()}');
    debugPrint('[API REQUEST] Body: ${jsonEncode(body)}');
    final response = await http.post(
      Uri.parse(url),
      headers: _headers(),
      body: jsonEncode(body),
    );
    debugPrint('[API RESPONSE] Status: ${response.statusCode}');
    debugPrint('[API RESPONSE] Body: ${response.body}');
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> uploadMultipart(
    String url, {
    File? photo,
    Map<String, String>? fields,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse(url));
    debugPrint('[API REQUEST] MULTIPART POST $url');
    debugPrint('[API REQUEST] Headers: ${_accessToken != null ? {'Authorization': 'Bearer $_accessToken'} : {}}');
    debugPrint('[API REQUEST] Fields: $fields');
    if (photo != null) debugPrint('[API REQUEST] Photo: ${photo.path}');
    // Add headers
    if (_accessToken != null) {
      request.headers['Authorization'] = 'Bearer $_accessToken';
    }
    // Add fields
    if (fields != null) {
      request.fields.addAll(fields);
    }
    // Add photo if provided
    if (photo != null) {
      request.files.add(
        await http.MultipartFile.fromPath('photo', photo.path),
      );
    }
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    debugPrint('[API RESPONSE] Status: ${response.statusCode}');
    debugPrint('[API RESPONSE] Body: ${response.body}');
    return _handleResponse(response);
  }

  static Map<String, String> _headers({bool isMultipart = false}) {
    return {
      'Content-Type': isMultipart ? 'multipart/form-data' : 'application/json',
      if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
    };
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    final data = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    } else {
      debugPrint('❌ API Error: ${response.statusCode} - ${data['error'] ?? data}');
      throw HttpException(data['error']?['message'] ?? 'Unknown error occurred');
    }
  }
}
