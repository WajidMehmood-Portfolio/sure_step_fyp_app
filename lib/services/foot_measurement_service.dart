import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class FootMeasurementService {
  static const String _baseUrl = 'https://foot-measurement-api.onrender.com';

  Future<Map<String, dynamic>> measureFoot(File imageFile, String token) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/measure-foot'),
      );

      request.headers['Authorization'] = 'Bearer $token';

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imageFile.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = json.decode(responseBody);
        return {
          'success': true,
          'foot_size': data['foot_size'],
          'recommended_uk_size': data['recommended_uk_size'],
          'last_measurement': data['last_measurement'],
        };
      } else {
        final errorData = json.decode(responseBody);
        return {
          'success': false,
          'error': errorData['detail'] ?? 'Measurement failed with status ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> getUserFootSize(int userId, String token) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/user/$userId/foot-size'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'foot_size': data['foot_size'],
          'recommended_uk_size': data['recommended_uk_size'],
          'last_measurement': data['last_measurement'],
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'error': errorData['detail'] ?? 'Failed to get foot size',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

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
          'api': data['api'],
          'version': data['version'],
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