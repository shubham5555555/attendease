import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';


class ApiService {
  static String? _accessToken;
  static String? _refreshToken;
  static Function? _onTokenRefreshFailed; // Callback to logout user

  static void setAccessToken(String token) => _accessToken = token;
  static void setRefreshToken(String token) => _refreshToken = token;
  static void setTokenRefreshFailedCallback(Function callback) => _onTokenRefreshFailed = callback;
  static void clearToken() {
    _accessToken = null;
    _refreshToken = null;
  }

  static Future<Map<String, dynamic>> get(String url, {Map<String, String>? params}) async {
     final uri = Uri.parse(url).replace(queryParameters: params);
     debugPrint('[API REQUEST] GET $uri');
     debugPrint('[API REQUEST] Headers: ${_headers()}');
     final response = await http.get(uri, headers: _headers());
     debugPrint('[API RESPONSE] Status: ${response.statusCode}');
     debugPrint('[API RESPONSE] Body: ${response.body}');
     return _handleResponse(response, () => get(url, params: params));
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
    return _handleResponse(response, () => post(url, body));
  }

  static Future<Map<String, dynamic>> put(String url, Map<String, dynamic> body) async {
    debugPrint('[API REQUEST] PUT $url');
    debugPrint('[API REQUEST] Headers: ${_headers()}');
    debugPrint('[API REQUEST] Body: ${jsonEncode(body)}');
    final response = await http.put(
      Uri.parse(url),
      headers: _headers(),
      body: jsonEncode(body),
    );
    debugPrint('[API RESPONSE] Status: ${response.statusCode}');
    debugPrint('[API RESPONSE] Body: ${response.body}');
    return _handleResponse(response, () => put(url, body));
  }

  static Future<Map<String, dynamic>> delete(String url) async {
    debugPrint('[API REQUEST] DELETE $url');
    debugPrint('[API REQUEST] Headers: ${_headers()}');
    final response = await http.delete(
      Uri.parse(url),
      headers: _headers(),
    );
    debugPrint('[API RESPONSE] Status: ${response.statusCode}');
    debugPrint('[API RESPONSE] Body: ${response.body}');
    return _handleResponse(response, () => delete(url));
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
    return _handleResponse(response, () => uploadMultipart(url, photo: photo, fields: fields));
  }

  static Map<String, String> _headers({bool isMultipart = false}) {
    return {
      'Content-Type': isMultipart ? 'multipart/form-data' : 'application/json',
      if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
    };
  }

  static bool _isRefreshing = false;

  static Future<Map<String, dynamic>> _handleResponse(
    http.Response response,
    Future<Map<String, dynamic>> Function() retryRequest,
  ) async {
    final data = jsonDecode(response.body);
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    } 
    
    // Handle token expiration (401 Unauthorized)
    if (response.statusCode == 401 && _refreshToken != null && !_isRefreshing) {
      debugPrint('🔄 Access token expired, attempting refresh...');
      _isRefreshing = true;
      
      try {
        final refreshed = await _refreshAccessToken();
        _isRefreshing = false;
        
        if (refreshed) {
          debugPrint('✅ Token refreshed successfully, retrying request...');
          return await retryRequest();
        } else {
          debugPrint('❌ Token refresh failed, logging out...');
          if (_onTokenRefreshFailed != null) {
            _onTokenRefreshFailed!();
          }
          throw HttpException('Session expired. Please login again.');
        }
      } catch (e) {
        _isRefreshing = false;
        debugPrint('❌ Token refresh error: $e');
        if (_onTokenRefreshFailed != null) {
          _onTokenRefreshFailed!();
        }
        throw HttpException('Session expired. Please login again.');
      }
    }
    
    debugPrint('❌ API Error: ${response.statusCode} - ${data['error'] ?? data}');
    throw HttpException(data['error']?['message'] ?? data['message'] ?? 'Unknown error occurred');
  }

  static Future<bool> _refreshAccessToken() async {
    try {
      // Import ApiConstants to get the refresh endpoint
      // For now, we'll construct it manually to avoid circular dependency
      final refreshUrl = _accessToken != null 
          ? _accessToken!.split('/v1/api').first + '/v1/api/auth/refresh'
          : 'http://localhost:3000/v1/api/auth/refresh';
      
      debugPrint('[API REQUEST] POST $refreshUrl (Token Refresh)');
      
      final response = await http.post(
        Uri.parse(refreshUrl),
        headers: {
          'Content-Type': 'application/json',
          if (_refreshToken != null) 'Authorization': 'Bearer $_refreshToken',
        },
        body: jsonEncode({'refreshToken': _refreshToken}),
      );
      
      debugPrint('[API RESPONSE] Status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final newAccessToken = data['data']['accessToken'];
          if (newAccessToken != null) {
            _accessToken = newAccessToken;
            debugPrint('✅ New access token obtained');
            return true;
          }
        }
      }
      
      return false;
    } catch (e) {
      debugPrint('❌ Refresh token error: $e');
      return false;
    }
  }
}
