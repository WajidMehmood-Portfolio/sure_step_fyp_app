import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();
  
  String? authToken;
  
  // Generic POST method
  Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool requiresAuth = false,
  }) async {
    return await _makeRequest('POST', endpoint, body, requiresAuth: requiresAuth);
  }
  
  // Generic PUT method
  Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> body, {
    bool requiresAuth = false,
  }) async {
    return await _makeRequest('PUT', endpoint, body, requiresAuth: requiresAuth);
  }
  
  // Generic GET method
  Future<dynamic> get(
    String endpoint, {
    bool requiresAuth = false,
  }) async {
    return await _makeRequest('GET', endpoint, null, requiresAuth: requiresAuth);
  }
  
  // Generic request method
  Future<dynamic> _makeRequest(
    String method,
    String endpoint,
    Map<String, dynamic>? body, {
    bool requiresAuth = false,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      
      final headers = Map<String, String>.from(ApiConstants.headers);
      
      // Add Authorization header if required
      if (requiresAuth && authToken != null) {
        headers['Authorization'] = 'Bearer $authToken';
      }
      
      print('API Request: $method $uri');
      if (body != null) {
        // Don't print passwords in logs
        final safeBody = Map<String, dynamic>.from(body);
        if (safeBody.containsKey('new_password')) {
          safeBody['new_password'] = '***';
        }
        if (safeBody.containsKey('confirm_password')) {
          safeBody['confirm_password'] = '***';
        }
        if (safeBody.containsKey('password')) {
          safeBody['password'] = '***';
        }
        print('Request Body: $safeBody');
      }
      
      http.Response response;
      
      if (method == 'POST') {
        response = await http.post(
          uri,
          headers: headers,
          body: jsonEncode(body),
        ).timeout(const Duration(seconds: 30));
      } else if (method == 'PUT') {
        response = await http.put(
          uri,
          headers: headers,
          body: jsonEncode(body),
        ).timeout(const Duration(seconds: 30));
      } else {
        response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 30));
      }
      
      print('API Response (${response.statusCode}): ${response.body}');
      
      // Handle different status codes
      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          return jsonDecode(response.body);
        } catch (e) {
          return {'message': response.body};
        }
      } else if (response.statusCode == 400) {
        // Try to get more specific error message
        try {
          final errorData = jsonDecode(response.body);
          if (errorData is Map<String, dynamic>) {
            if (errorData.containsKey('detail')) {
              throw {'error': errorData['detail']};
            } else if (errorData.containsKey('error')) {
              throw {'error': errorData['error']};
            } else if (errorData.containsKey('message')) {
              throw {'error': errorData['message']};
            }
          }
        } catch (_) {
          // If we can't parse the error, use generic message
        }
        throw {'error': 'Bad request. Please check your input.'};
      } else if (response.statusCode == 401) {
        throw {'error': 'Unauthorized. Token may have expired.'};
      } else if (response.statusCode == 404) {
        throw {'error': 'Endpoint not found.'};
      } else if (response.statusCode == 422) {
        // Handle validation errors
        try {
          final errorData = jsonDecode(response.body);
          return {'error': _extractValidationError(errorData)};
        } catch (e) {
          throw {'error': 'Validation failed'};
        }
      } else if (response.statusCode >= 500) {
        throw {'error': 'Server error. Please try again later.'};
      } else {
        throw {'error': 'Request failed with status ${response.statusCode}'};
      }
    } on TimeoutException catch (_) {
      throw {'error': 'Request timeout. Please check your connection.'};
    } catch (e) {
      print('API Exception: $e');
      if (e is Map<String, dynamic>) {
        rethrow;
      }
      throw {'error': 'Network error: ${e.toString()}'};
    }
  }
  
  String _extractValidationError(dynamic errorData) {
    if (errorData is Map<String, dynamic>) {
      if (errorData.containsKey('detail')) {
        final detail = errorData['detail'];
        if (detail is String) {
          return detail;
        } else if (detail is List && detail.isNotEmpty) {
          // Try to extract the first error message
          final firstError = detail[0];
          if (firstError is Map && firstError.containsKey('msg')) {
            return firstError['msg'].toString();
          }
        }
      }
    }
    return 'Validation failed';
  }
  
  // Set auth token
  void setAuthToken(String token) {
    authToken = token;
    print('Auth token set: ${token.substring(0, 20)}...');
  }
  
  // Clear auth token (logout)
  void clearAuthToken() {
    authToken = null;
    print('Auth token cleared');
  }
  
  // Get auth token
  String? getAuthToken() {
    return authToken;
  }
  
  // Check if user is authenticated
  bool isAuthenticated() {
    return authToken != null && authToken!.isNotEmpty;
  }
}