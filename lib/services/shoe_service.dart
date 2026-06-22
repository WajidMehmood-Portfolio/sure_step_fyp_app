import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/shoe_model.dart';

class ShoeService {
  static const String _baseUrl = 'https://shoe-service-api.onrender.com';
  
  // Get shoe recommendations for authenticated user
  Future<Map<String, dynamic>> getRecommendations(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/shoes/recommendations'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      print('Shoe API Response Status: ${response.statusCode}');
      print('Shoe API Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true) {
          // Parse shoes list
          final List<dynamic> shoesJson = data['shoes'] ?? [];
          final List<Shoe> shoes = shoesJson.map((json) => Shoe.fromJson(json)).toList();
          
          return {
            'success': true,
            'user_id': data['user_id'],
            'foot_size': data['foot_size'],
            'has_ulcer': data['has_ulcer'] ?? false,
            'shoes': shoes,
          };
        } else {
          return {
            'success': false,
            'error': data['message'] ?? 'Failed to get recommendations',
          };
        }
      } else if (response.statusCode == 401) {
        return {
          'success': false,
          'error': 'Session expired. Please login again.',
        };
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'error': 'Recommendation service not available',
        };
      } else {
        String errorMessage = 'Failed to load shoe recommendations';
        try {
          final errorData = json.decode(response.body);
          if (errorData['detail'] != null) {
            errorMessage = errorData['detail'];
          }
        } catch (_) {}
        
        return {
          'success': false,
          'error': errorMessage,
        };
      }
    } catch (e) {
      print('Shoe API Exception: $e');
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }
  
  // Debug: Check user data (for testing)
  Future<Map<String, dynamic>> debugUser(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/debug/user/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': json.decode(response.body),
        };
      } else {
        return {
          'success': false,
          'error': 'Failed to get user data',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
  
  // Debug: Test recommendations without token (for testing)
  Future<Map<String, dynamic>> debugTestRecommendations(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/debug/test-recommendations/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true && data['result'] != null) {
          final result = data['result'];
          final List<dynamic> shoesJson = result['shoes'] ?? [];
          final List<Shoe> shoes = shoesJson.map((json) => Shoe.fromJson(json)).toList();
          
          return {
            'success': true,
            'user_id': result['user_id'],
            'foot_size': result['foot_size'],
            'has_ulcer': result['has_ulcer'] ?? false,
            'shoes': shoes,
          };
        } else {
          return {
            'success': false,
            'error': data['message'] ?? 'Failed to get recommendations',
          };
        }
      } else {
        return {
          'success': false,
          'error': 'Failed to load recommendations',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
  
  // Health check
  Future<Map<String, dynamic>> checkHealth() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/health'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'status': data['status'],
        };
      } else {
        return {
          'success': false,
          'error': 'API not responding',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}