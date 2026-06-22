import 'api_service.dart';
import 'constants.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  
  // Store verified JWT token and email for reset process
  String? _verifiedResetToken;  // JWT token from verification
  String? _verifiedEmail;

  // ===================== SIGNUP =====================
  Future<Map<String, dynamic>> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.signup,
        {
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
          'password': password,
          'confirm_password': confirmPassword,
        },
      );

      // Handle response - according to Swagger, it returns a string or error
      if (response is Map<String, dynamic>) {
        // Check if it's an error response
        if (response.containsKey('detail')) {
          return {
            'success': false,
            'error': _extractErrorMessage(response),
          };
        }
        
        // Check for successful signup response
        if (response.containsKey('user_id') && response.containsKey('message')) {
          return {
            'success': true,
            'message': response['message'],
            'user_id': response['user_id'],
          };
        }
        
        // Try to extract message
        return {
          'success': true,
          'message': response['message'] ?? 'Registration successful!',
        };
      } else if (response is String) {
        return {
          'success': true,
          'message': response,
        };
      }
      
      return {
        'success': true,
        'message': 'Registration successful!',
      };
    } catch (e) {
      print('Signup error: $e');
      return {
        'success': false,
        'error': _handleError(e),
      };
    }
  }

  // ===================== LOGIN =====================
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.login,
        {
          'email': email,
          'password': password,
        },
      );

      // According to Swagger, login returns { "token": "string", "user_id": 0 }
      if (response is Map<String, dynamic>) {
        if (response.containsKey('token') && response.containsKey('user_id')) {
          // Store the token
          _apiService.setAuthToken(response['token']);
          
          return {
            'success': true,
            'message': 'Login successful!',
            'user_id': response['user_id'],
            'token': response['token'],
          };
        } else if (response.containsKey('detail')) {
          return {
            'success': false,
            'error': _extractErrorMessage(response),
          };
        }
      }
      
      return {
        'success': false,
        'error': 'Invalid response format',
      };
    } catch (e) {
      print('Login error: $e');
      return {
        'success': false,
        'error': _handleError(e),
      };
    }
  }

  // ===================== FORGOT PASSWORD =====================
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      // Clear previous verification data
      _verifiedResetToken = null;
      _verifiedEmail = null;
      
      final response = await _apiService.post(
        ApiConstants.forgotPassword,
        {'email': email},
      );

      if (response is Map<String, dynamic> && response.containsKey('error')) {
        return {
          'success': false,
          'error': response['error'],
        };
      }
      
      // Store the email for later use
      _verifiedEmail = email;
      
      return {
        'success': true,
        'message': response is String ? response : 'Reset code sent to your email!',
      };
    } catch (e) {
      print('Forgot password error: $e');
      return {
        'success': false,
        'error': _handleError(e),
      };
    }
  }

  // ===================== VERIFY RESET TOKEN =====================
  Future<Map<String, dynamic>> verifyResetToken({
    required String email,
    required String token,  // This is the 6-digit code
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.verifyResetToken,
        {
          'email': email,
          'token': token,
        },
      );

      if (response is Map<String, dynamic> && response.containsKey('error')) {
        return {
          'success': false,
          'error': response['error'],
        };
      }
      
      // Extract the JWT reset token from the response
      String? resetToken;
      if (response is Map<String, dynamic>) {
        if (response.containsKey('reset_token')) {
          resetToken = response['reset_token'].toString();
        } else if (response.containsKey('token')) {
          resetToken = response['token'].toString();
        }
      }
      
      if (resetToken == null || resetToken.isEmpty) {
        return {
          'success': false,
          'error': 'No reset token received from server. Please try again.',
        };
      }
      
      // Store the verified JWT token and email
      _verifiedResetToken = resetToken;
      _verifiedEmail = email;
      
      return {
        'success': true,
        'message': response is Map<String, dynamic> 
            ? (response['message'] ?? 'Token verified successfully!')
            : 'Token verified successfully!',
        'reset_token': resetToken,  // Pass it back for debugging
      };
    } catch (e) {
      return {
        'success': false,
        'error': _handleError(e),
      };
    }
  }

  // ===================== RESET PASSWORD =====================
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String token,  // This should be the JWT token, but we'll use stored one
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      // Use stored verified email if available
      final emailToUse = _verifiedEmail ?? email;
      
      // Use stored JWT reset token
      if (_verifiedResetToken == null || _verifiedResetToken!.isEmpty) {
        return {
          'success': false,
          'error': 'Reset token not found. Please restart the verification process.',
        };
      }
      
      print('Using JWT reset token: ${_verifiedResetToken!.substring(0, 30)}...');
      
      final response = await _apiService.post(
        ApiConstants.resetPassword,
        {
          'email': emailToUse,
          'token': _verifiedResetToken!,  // Use the JWT token
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        },
      );

      if (response is Map<String, dynamic> && response.containsKey('error')) {
        return {
          'success': false,
          'error': response['error'],
        };
      }
      
      // Clear stored verification data after successful reset
      _verifiedResetToken = null;
      _verifiedEmail = null;
      
      return {
        'success': true,
        'message': response is String ? response : 'Password reset successfully!',
      };
    } catch (e) {
      return {
        'success': false,
        'error': _handleError(e),
      };
    }
  }

  // ===================== UPDATE USER INFO =====================
  Future<Map<String, dynamic>> saveUserInfo({
    required int userId,
    required String ageRange,
    required String weightRange,
    required String footSizeRange,
    required String purpose,
  }) async {
    try {
      // Convert ranges to actual values
      final age = _convertAgeRangeToInt(ageRange);
      final weight = _convertWeightRangeToFloat(weightRange);
      final footSize = _convertFootSizeRangeToFloat(footSizeRange);
      
      final response = await _apiService.put(
        ApiConstants.updateInfo,
        {
          'user_id': userId,
          'age': age,
          'weight': weight,
          'foot_size': footSize,
          'purpose': purpose,
        },
        requiresAuth: true,
      );

      if (response is Map<String, dynamic>) {
        if (response.containsKey('detail')) {
          return {
            'success': false,
            'error': _extractErrorMessage(response),
          };
        }
        
        // Check for successful update
        if (response.containsKey('success') && response['success'] == true) {
          return {
            'success': true,
            'message': response['message'] ?? 'Profile updated successfully!',
          };
        }
        
        return {
          'success': true,
          'message': response['message'] ?? 'Profile updated successfully!',
        };
      } else if (response is String) {
        return {
          'success': true,
          'message': response,
        };
      }
      
      return {
        'success': true,
        'message': 'Profile updated successfully!',
      };
    } catch (e) {
      print('Save user info error: $e');
      return {
        'success': false,
        'error': _handleError(e),
      };
    }
  }

  // ===================== HELPER METHODS =====================
  String _extractErrorMessage(Map<String, dynamic> response) {
    if (response.containsKey('detail')) {
      if (response['detail'] is String) {
        return response['detail'];
      } else if (response['detail'] is List) {
        if (response['detail'].isNotEmpty) {
          final firstError = response['detail'][0];
          if (firstError is Map && firstError.containsKey('msg')) {
            return firstError['msg'];
          }
        }
        return 'Validation error occurred';
      }
    }
    
    // Try other possible error fields
    if (response.containsKey('error')) {
      return response['error'].toString();
    }
    
    if (response.containsKey('message')) {
      return response['message'].toString();
    }
    
    return 'An error occurred';
  }

  String _handleError(dynamic error) {
    if (error is Map<String, dynamic>) {
      if (error.containsKey('error')) {
        final errorMsg = error['error'].toString();
        
        // Handle specific reset password errors
        if (errorMsg.contains('token') && errorMsg.contains('expired')) {
          return 'Reset token has expired. Please request a new code.';
        } else if (errorMsg.contains('token') && errorMsg.contains('invalid')) {
          return 'Invalid reset token. Please enter the correct code.';
        } else if (errorMsg.contains('email') && errorMsg.contains('not found')) {
          return 'Email not found. Please check and try again.';
        }
        
        return errorMsg;
      }
      return _extractErrorMessage(error);
    }
    
    final errorStr = error.toString();
    
    // Check for specific error patterns
    if (errorStr.contains('email') && 
        (errorStr.contains('exist') || 
         errorStr.contains('already') ||
         errorStr.contains('taken'))) {
      return 'Email already exists. Please use a different email.';
    } else if (errorStr.contains('Failed host lookup') ||
               errorStr.contains('Network is unreachable') ||
               errorStr.contains('SocketException') ||
               errorStr.contains('Connection refused')) {
      return 'No internet connection. Please check your network.';
    } else if (errorStr.contains('TimeoutException')) {
      return 'Request timeout. Please check your connection.';
    } else if (errorStr.contains('400')) {
      return 'Bad request. Please check your input.';
    } else if (errorStr.contains('401')) {
      return 'Invalid email or password.';
    } else if (errorStr.contains('404')) {
      return 'Service not found.';
    } else if (errorStr.contains('422')) {
      return 'Validation error. Please check your input.';
    } else if (errorStr.contains('500')) {
      return 'Server error. Please try again later.';
    }
    
    return 'An error occurred. Please try again.';
  }

  // ===================== CONVERSION METHODS =====================
  int _convertAgeRangeToInt(String ageRange) {
    try {
      final parts = ageRange.split('-');
      if (parts.length == 2) {
        final minAge = int.parse(parts[0].trim());
        final maxAge = int.parse(parts[1].trim());
        return ((minAge + maxAge) ~/ 2);
      }
      return int.tryParse(ageRange.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    } catch (e) {
      return 0;
    }
  }

  double _convertWeightRangeToFloat(String weightRange) {
    try {
      final parts = weightRange.split('-');
      if (parts.length == 2) {
        final minWeight = double.parse(parts[0].replaceAll(RegExp(r'[^0-9.]'), ''));
        final maxWeight = double.parse(parts[1].replaceAll(RegExp(r'[^0-9.]'), ''));
        return (minWeight + maxWeight) / 2;
      }
      return double.tryParse(weightRange.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double _convertFootSizeRangeToFloat(String footSizeRange) {
    try {
      final parts = footSizeRange.split('-');
      if (parts.length == 2) {
        final minSize = double.parse(parts[0].replaceAll(RegExp(r'[^0-9.]'), ''));
        final maxSize = double.parse(parts[1].replaceAll(RegExp(r'[^0-9.]'), ''));
        return (minSize + maxSize) / 2;
      }
      return double.tryParse(footSizeRange.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  // ===================== LOGOUT =====================
  void logout() {
    _apiService.clearAuthToken();
  }

  // ===================== CHECK AUTH STATUS =====================
  bool isLoggedIn() {
    return _apiService.isAuthenticated();
  }

  String? getToken() {
    return _apiService.authToken;
  }
  
  // Get user ID from token (if stored)
  int? getUserId() {
    // You might want to store user ID separately or decode it from token
    return null;
  }
}