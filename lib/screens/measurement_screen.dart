import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:convert';
import '../widgets/profile_options_sheet.dart';
import '../widgets/app_drawer.dart';
import '../helpers/route_constants.dart';
import '../helpers/dialog_helper.dart';
import '../helpers/app_theme.dart';
import '../widgets/modern_widgets.dart';

class MeasurementScreen extends StatefulWidget {
  final String username;
  final String userEmail;
  final String token;
  final int? userId;

  const MeasurementScreen({
    super.key,
    required this.username,
    required this.userEmail,
    required this.token,
    this.userId,
  });

  @override
  State<MeasurementScreen> createState() => _MeasurementScreenState();
}

class _MeasurementScreenState extends State<MeasurementScreen> {
  File? _selectedImage;
  bool _isUploading = false;
  Map<String, dynamic>? _measurementResult;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
  }

  void _openProfileSheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProfileOptionsSheet(
        username: widget.username,
        userEmail: widget.userEmail,
        onLogout: _logout,
      ),
    );
  }

  void _logout() {
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: AppTheme.surface,
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.error.withValues(alpha: 0.1),
                  ),
                  child: const Icon(Icons.logout_rounded, color: AppTheme.error, size: 32),
                ),
                const SizedBox(height: 16),
                const Text('Logout', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Are you sure you want to logout?', style: TextStyle(fontSize: 14), textAlign: TextAlign.center),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        text: 'Cancel',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: Colors.white),
                        child: const Text('Logout'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToShoeRecommendations() {
    Navigator.pushNamed(
      context,
      RouteConstants.shoeList,
      arguments: {
        'username': widget.username,
        'userEmail': widget.userEmail,
        'userId': widget.userId,
        'token': widget.token,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      drawer: AppDrawer(
        username: widget.username,
        userEmail: widget.userEmail,
        userId: widget.userId,
        token: widget.token,
        currentRoute: RouteConstants.measurement,
        onLogout: _logout,
      ),
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryTeal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.menu_rounded, color: AppTheme.primaryTeal, size: 20),
            ),
          ),
        ),
        title: const Text('MEASUREMENT'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: _openProfileSheet,
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_outline, color: AppTheme.primaryTeal, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildCaptureSection(),
            if (_measurementResult != null) ...[
              const SizedBox(height: 24),
              _buildResultSection(),
              const SizedBox(height: 24),
              _buildShoeAction(),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCaptureSection() {
    return AnimatedFadeSlideIn(
      child: ModernCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SectionHeader(
              title: 'Measure Your Foot',
              subtitle: 'Place your foot on an A4 paper for reference',
            ),
            const SizedBox(height: 24),
            
            GestureDetector(
              onTap: _selectedImage == null ? _selectImage : null,
              child: Container(
                width: double.infinity,
                height: 240,
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedImage != null ? AppTheme.primaryTeal : AppTheme.border,
                    width: 2,
                  ),
                ),
                child: _selectedImage == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_photo_alternate_outlined, size: 48, color: AppTheme.textPlaceholder),
                          const SizedBox(height: 16),
                          const Text(
                            'Select foot image',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPlaceholder,
                            ),
                          ),
                          const SizedBox(height: 20),
                          // ============================================
                          // NEW: Image Quality Requirements
                          // ============================================
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryTeal.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.primaryTeal.withValues(alpha: 0.15),
                              ),
                            ),
                            child: Column(
                              children: [
                                _buildRequirementItem(
                                  icon: Icons.high_quality_rounded,
                                  text: 'Use high-quality image',
                                  color: AppTheme.primaryTeal,
                                ),
                                const SizedBox(height: 8),
                                _buildRequirementItem(
                                  icon: Icons.dark_mode_rounded,
                                  text: 'Background should be dark/black for clear A4 paper visibility',
                                  color: AppTheme.primaryTeal,
                                ),
                              ],
                            ),
                          ),
                          // ============================================
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(_selectedImage!, fit: BoxFit.cover),
                      ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            if (_selectedImage == null) ...[
              GradientButton(
                text: 'Choose from Gallery',
                onPressed: _selectImage,
                icon: Icons.photo_library_outlined,
              ),
            ] else if (_measurementResult == null) ...[
              GradientButton(
                text: 'Calculate Size',
                onPressed: _processImage,
                isLoading: _isUploading,
                icon: Icons.straighten_rounded,
              ),
              const SizedBox(height: 12),
              SecondaryButton(
                text: 'Clear',
                onPressed: () => setState(() => _selectedImage = null),
                icon: Icons.close,
              ),
            ] else ...[
              SecondaryButton(
                text: 'Take New Measurement',
                onPressed: () => setState(() {
                  _selectedImage = null;
                  _measurementResult = null;
                }),
                icon: Icons.refresh_rounded,
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============================================================
  // NEW: Helper widget for requirement items
  // ============================================================
  Widget _buildRequirementItem({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultSection() {
    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 200),
      child: ModernCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SectionHeader(
              title: 'Your Measurements',
              subtitle: 'Precision AI analysis complete',
            ),
            const SizedBox(height: 24),
            
            Row(
              children: [
                Expanded(
                  child: _buildMeasurementTile(
                    'Foot Length',
                    _getFootSizeText(),
                    Icons.straighten,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildMeasurementTile(
                    'Recommended Size',
                    'UK ${_getRecommendedSizeText()}',
                    Icons.check_circle_outline,
                    isPrimary: true,
                  ),
                ),
              ],
            ),
            
            if (_measurementResult!['measurement_time'] != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      'Measured on: ${_formatDate(_measurementResult!['measurement_time'])}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementTile(String label, String value, IconData icon, {bool isPrimary = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPrimary ? AppTheme.primaryTeal.withValues(alpha: 0.1) : AppTheme.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isPrimary ? AppTheme.primaryTeal.withValues(alpha: 0.3) : AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: isPrimary ? AppTheme.primaryTeal : AppTheme.textSecondary),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isPrimary ? AppTheme.primaryTeal : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShoeAction() {
    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 400),
      child: ModernCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SectionHeader(
              title: 'Personalized Shoes',
              subtitle: 'Find perfect footwear for your size',
            ),
            const SizedBox(height: 24),
            GradientButton(
              text: 'Shoe Recommendations',
              onPressed: _navigateToShoeRecommendations,
              icon: Icons.shopping_bag_outlined,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BUSINESS LOGIC METHODS (100% preserved)
  // ============================================================
  Future<void> _selectImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _measurementResult = null;
        });
      }
    } catch (e) {
      _showErrorDialog('Failed to select image: ${e.toString()}');
    }
  }

  Future<void> _processImage() async {
    if (_selectedImage == null || widget.token.isEmpty) return;

    setState(() => _isUploading = true);

    try {
      final result = await _uploadToFootMeasurementAPI(_selectedImage!, widget.token);
      setState(() => _isUploading = false);

      if (result['success'] == true) {
        setState(() => _measurementResult = result);
        _showSuccessDialog('Foot measurement completed successfully!');
      } else {
        _showErrorDialog(result['error'] ?? 'Failed to measure foot');
      }
    } catch (e) {
      setState(() => _isUploading = false);
      _showErrorDialog('Network error: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> _uploadToFootMeasurementAPI(File imageFile, String token) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://foot-measurement-api.onrender.com/measure-foot'),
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
          'foot_length_cm': data['foot_length_cm'],
          'recommended_uk_size': data['recommended_uk_size'],
          'measurement_time': data['measurement_time'],
          'confidence': data['confidence'],
          'user_id': data['user_id'],
          'user_name': data['user_name'],
          'previous_foot_size_cm': data['previous_foot_size_cm'],
          'message': data['message'],
        };
      } else {
        final errorData = json.decode(responseBody);
        return {
          'success': false,
          'error': errorData['detail'] ?? 'Upload failed with status ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  String _getFootSizeText() {
    final footLength = _measurementResult!['foot_length_cm'] ?? 'N/A';
    if (footLength == 'N/A') return 'N/A cm';
    try {
      if (footLength is num) return '${footLength.toStringAsFixed(2)} cm';
      final parsedSize = double.tryParse(footLength.toString());
      if (parsedSize != null) return '${parsedSize.toStringAsFixed(2)} cm';
      return '$footLength cm';
    } catch (e) {
      return 'N/A cm';
    }
  }

  String _getRecommendedSizeText() {
    final recommendedSize = _measurementResult!['recommended_uk_size'] ?? 'N/A';
    return recommendedSize.toString();
  }

  void _showSuccessDialog(String message) {
    DialogHelper.showSuccessDialog(context, message);
  }

  void _showErrorDialog(String message) {
    DialogHelper.showErrorDialog(context, message);
  }

  String _formatDate(String dateString) {
    try {
      final dateTime = DateTime.parse(dateString);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }
}