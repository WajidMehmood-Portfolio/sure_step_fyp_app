// File: lib/services/admin_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminService {
  static const String _baseUrl = 'https://fyp-admin-api.onrender.com';

  // ============ USER MANAGEMENT ============
  
  // Get all users
  Future<Map<String, dynamic>> getUsers({int skip = 0, int limit = 100}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/users/?skip=$skip&limit=$limit'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': json.decode(response.body),
        };
      } else {
        return {
          'success': false,
          'error': 'Failed to fetch users: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  // Get single user
  Future<Map<String, dynamic>> getUser(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/users/$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': json.decode(response.body),
        };
      } else {
        return {
          'success': false,
          'error': 'User not found',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  // Create user
  Future<Map<String, dynamic>> createUser(Map<String, dynamic> userData) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/users/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(userData),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': json.decode(response.body),
          'message': 'User created successfully',
        };
      } else {
        return {
          'success': false,
          'error': 'Failed to create user: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  // Update user
  Future<Map<String, dynamic>> updateUser(int userId, Map<String, dynamic> userData) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/users/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(userData),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': json.decode(response.body),
          'message': 'User updated successfully',
        };
      } else {
        return {
          'success': false,
          'error': 'Failed to update user: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  // Delete user
  Future<Map<String, dynamic>> deleteUser(int userId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/users/$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'User deleted successfully',
        };
      } else {
        return {
          'success': false,
          'error': 'Failed to delete user: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  // ============ SHOE MANAGEMENT ============
  
  // Get all shoes
  Future<Map<String, dynamic>> getShoes({int skip = 0, int limit = 100}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/shoes/?skip=$skip&limit=$limit'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': json.decode(response.body),
        };
      } else {
        return {
          'success': false,
          'error': 'Failed to fetch shoes: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  // Get single shoe
  Future<Map<String, dynamic>> getShoe(int shoeId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/shoes/$shoeId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': json.decode(response.body),
        };
      } else {
        return {
          'success': false,
          'error': 'Shoe not found',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  // Create shoe
  Future<Map<String, dynamic>> createShoe(Map<String, dynamic> shoeData) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/shoes/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(shoeData),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': json.decode(response.body),
          'message': 'Shoe created successfully',
        };
      } else {
        return {
          'success': false,
          'error': 'Failed to create shoe: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  // Update shoe
  Future<Map<String, dynamic>> updateShoe(int shoeId, Map<String, dynamic> shoeData) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/shoes/$shoeId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(shoeData),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': json.decode(response.body),
          'message': 'Shoe updated successfully',
        };
      } else {
        return {
          'success': false,
          'error': 'Failed to update shoe: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }

  // Delete shoe
  Future<Map<String, dynamic>> deleteShoe(int shoeId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/shoes/$shoeId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Shoe deleted successfully',
        };
      } else {
        return {
          'success': false,
          'error': 'Failed to delete shoe: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }
}