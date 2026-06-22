import 'dart:io';
import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'constants.dart';

class UlcerDetectionService {
  static final UlcerDetectionService _instance = UlcerDetectionService._internal();
  factory UlcerDetectionService() => _instance;
  UlcerDetectionService._internal();

  // Use ApiConstants for URL
  static String get _baseUrl => ApiConstants.ulcerBaseUrl;
  
  // Create a logger instance
  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 80,
      colors: true,
      printEmojis: true,
      printTime: false,
    ),
  );
  
  // detectUlcer method
  Future<Map<String, dynamic>> detectUlcer(File imageFile, String token) async {
    _logger.i('🚀 Starting ulcer detection...');
    _logger.d('📁 Image: ${imageFile.path}');
    _logger.d('🌐 API URL: $_baseUrl${ApiConstants.detectUlcer}');
    
    try {
      // Read file bytes first (more reliable for upload)
      final fileBytes = await imageFile.readAsBytes();
      
      // Create request using ApiConstants
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl${ApiConstants.detectUlcer}'),
      );
      
      // Add headers
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';
      
      // Add file using bytes (more stable than fromPath)
      request.files.add(http.MultipartFile.fromBytes(
        'file',
        fileBytes,
        filename: 'ulcer_scan.jpeg',
        contentType: http.MediaType('image', 'jpeg'),
      ));
      
      _logger.d('📤 Sending request to Hugging Face API...');
      
      // Send request with timeout (increased for Hugging Face cold start)
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 180),  // 3 minutes for HF cold start
      );
      
      final responseBody = await streamedResponse.stream.bytesToString();
      
      _logger.d('📥 Response Status: ${streamedResponse.statusCode}');
      
      // Parse response
      if (streamedResponse.statusCode == 200) {
        final data = json.decode(responseBody);
        _logger.i('✅ Detection successful: ${data['prediction']}');
        _logger.i('✅ Confidence: ${(data['confidence'] * 100).toStringAsFixed(1)}%');
        
        return {
          'success': true,
          'user_id': data['user_id'],
          'prediction': data['prediction'],
          'confidence': data['confidence'],
          'probabilities': data['probabilities'],
          'image_info': data['image_info'],
        };
      } else if (streamedResponse.statusCode == 503) {
        _logger.w('⚠️ Server is waking up (cold start)...');
        return {
          'success': false,
          'error': 'Server is waking up from sleep. Please try again in 30-60 seconds.',
        };
      } else if (streamedResponse.statusCode == 401) {
        _logger.e('🔒 Authentication failed');
        return {
          'success': false,
          'error': 'Session expired. Please login again.',
        };
      } else {
        _logger.e('❌ Detection failed: $responseBody');
        return {
          'success': false,
          'error': 'Detection failed with status ${streamedResponse.statusCode}',
        };
      }
    } on TimeoutException {
      _logger.e('⏰ Request timed out (180s)');
      return {
        'success': false,
        'error': 'Request timed out. The Hugging Face server might be starting up. Please try again in 1-2 minutes.',
      };
    } on SocketException catch (e) {
      _logger.e('🔌 Socket Error: $e');
      return {
        'success': false,
        'error': 'Cannot connect to Hugging Face API. Please check your internet connection.',
      };
    } on http.ClientException catch (e) {
      _logger.e('🌐 Client Error: $e');
      return {
        'success': false,
        'error': 'Connection error. The server may be sleeping. Please try again.',
      };
    } catch (e) {
      _logger.e('❌ Unexpected Error: $e');
      return {
        'success': false,
        'error': 'Unexpected error: ${e.toString()}',
      };
    }
  }
  
  // Health check using ApiConstants
  Future<Map<String, dynamic>> checkHealth() async {
    try {
      _logger.d('🏥 Checking API health at $_baseUrl${ApiConstants.ulcerHealth}');
      
      final client = http.Client();
      try {
        final response = await client.get(
          Uri.parse('$_baseUrl${ApiConstants.ulcerHealth}'),
        ).timeout(const Duration(seconds: 30));
        
        _logger.d('📊 Health check response: ${response.statusCode}');
        
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          _logger.i('✅ API Status: ${data['status']}');
          _logger.i('🤖 Model Loaded: ${data['model_loaded']}');
          
          return {
            'success': true,
            'status': data['status'] ?? 'healthy',
            'model_loaded': data['model_loaded'] ?? false,
            'model_type': data['model_type'] ?? 'pytorch',
            'device': data['device'] ?? {},
          };
        } else {
          return {
            'success': false,
            'error': 'API returned status ${response.statusCode}',
          };
        }
      } finally {
        client.close();
      }
    } on SocketException {
      _logger.w('⚠️ Cannot connect to API (may be sleeping)');
      return {
        'success': false,
        'error': 'Cannot connect to Hugging Face API at $_baseUrl. Server may be sleeping.',
      };
    } on TimeoutException {
      _logger.w('⏰ Health check timed out');
      return {
        'success': false,
        'error': 'Health check timed out. Server may be waking up.',
      };
    } catch (e) {
      _logger.e('❌ Health check error: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
  
  // Method to get ulcer history
  Future<Map<String, dynamic>> getUlcerHistory(String token) async {
    try {
      _logger.d('📜 Fetching ulcer history from $_baseUrl${ApiConstants.ulcerHistory}');
      
      final client = http.Client();
      try {
        final response = await client.get(
          Uri.parse('$_baseUrl${ApiConstants.ulcerHistory}'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ).timeout(const Duration(seconds: 30));
        
        _logger.d('📊 History response: ${response.statusCode}');
        
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          _logger.i('✅ Fetched ${data['total_predictions']} history entries');
          return {
            'success': true,
            'history': data['history'] ?? [],
            'total_predictions': data['total_predictions'] ?? 0,
            'user_id': data['user_id'],
          };
        } else if (response.statusCode == 401) {
          return {
            'success': false,
            'error': 'Session expired. Please login again.',
          };
        } else {
          return {
            'success': false,
            'error': 'Failed to fetch history (Status: ${response.statusCode})',
          };
        }
      } finally {
        client.close();
      }
    } on SocketException {
      return {
        'success': false,
        'error': 'Cannot connect to API server. Please check your internet.',
      };
    } on TimeoutException {
      return {
        'success': false,
        'error': 'Request timed out. Server may be sleeping.',
      };
    } catch (e) {
      _logger.e('❌ History fetch error: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}