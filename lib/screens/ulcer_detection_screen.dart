import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../widgets/profile_options_sheet.dart';
import '../widgets/app_drawer.dart';
import '../helpers/route_constants.dart';
import '../services/ulcer_service.dart';
import '../helpers/dialog_helper.dart';
import '../helpers/app_theme.dart';
import '../widgets/modern_widgets.dart';

class UlcerDetectionScreen extends StatefulWidget {
  final String username;
  final String userEmail;
  final int? userId;
  final String? token;

  const UlcerDetectionScreen({
    super.key,
    required this.username,
    required this.userEmail,
    this.userId,
    this.token,
  });

  @override
  State<UlcerDetectionScreen> createState() => _UlcerDetectionScreenState();
}

class _UlcerDetectionScreenState extends State<UlcerDetectionScreen> {
  late String _username;
  late String _userEmail;
  late int? _userId;
  late String? _token;
  
  bool _hasUlcer = false;
  bool _ulcerChecked = false;
  bool _isUploading = false;
  File? _selectedImage;
  
  // Detection results
  Map<String, dynamic>? _detectionResult;
  
  final UlcerDetectionService _ulcerService = UlcerDetectionService();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _username = widget.username;
    _userEmail = widget.userEmail;
    _userId = widget.userId;
    _token = widget.token;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkApiHealth();
    });
  }

  Future<void> _checkApiHealth() async {
    try {
      final health = await _ulcerService.checkHealth();
      if (health['success']) {
        debugPrint('✅ API Healthy - Model: ${health['model_loaded']}');
      }
    } catch (e) {
      debugPrint('Health check error: $e');
    }
  }

  void _openProfileSheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProfileOptionsSheet(
        username: _username,
        userEmail: _userEmail,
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

  void _navigateToMeasurement() {
    Navigator.pushNamed(
      context, 
      RouteConstants.measurement,
      arguments: {
        'username': _username,
        'userEmail': _userEmail,
        'userId': _userId,
        'token': _token,
        'hasUlcer': _hasUlcer,
        'ulcerChecked': _ulcerChecked,
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      
      if (pickedFile != null) {
        final originalFile = File(pickedFile.path);
        final fileSize = await originalFile.length();
        if (fileSize > 10 * 1024 * 1024) {
          DialogHelper.showErrorDialog(context, 'Image is too large. Please select an image smaller than 10MB.');
          return;
        }
        final cleanFile = await _createCleanImageCopy(originalFile);
        setState(() {
          _selectedImage = cleanFile;
          _detectionResult = null;
        });
      }
    } catch (e) {
      DialogHelper.showErrorDialog(context, 'Failed to pick image: ${e.toString()}');
    }
  }

  Future<File> _createCleanImageCopy(File originalFile) async {
    try {
      final bytes = await originalFile.readAsBytes();
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final cleanFile = File('${tempDir.path}/ulcer_scan_$timestamp.jpeg');
      await cleanFile.writeAsBytes(bytes);
      return cleanFile;
    } catch (e) {
      return originalFile;
    }
  }

  Future<void> _processImage(File imageFile) async {
    if (_token == null || _token!.isEmpty) {
      DialogHelper.showErrorDialog(context, 'Authentication token not found. Please login again.');
      return;
    }
    
    setState(() => _isUploading = true);
    
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (ctx) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppLoadingIndicator(),
                SizedBox(height: 24),
                Text('Analyzing Foot Image',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('Our AI is examining your image for potential issues.',
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                    textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
    
    try {
      final result = await _ulcerService.detectUlcer(imageFile, _token!);
      
      if (mounted && Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      
      if (!mounted) return;
      
      setState(() => _isUploading = false);
      
      if (result['success'] == true) {
        final prediction = result['prediction'] as String? ?? 'Unknown';
        
        setState(() {
          _detectionResult = result;
          _hasUlcer = prediction == 'Abnormal' || prediction == 'Ulcer' || prediction == 'Wound';
          _ulcerChecked = true;
        });
        
        _showResultDialog(prediction, (result['confidence'] as num? ?? 0.0).toDouble());
      } else {
        _showErrorDialog(result['error'] ?? 'Detection failed');
      }
    } catch (e) {
      if (mounted && Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (mounted) {
        setState(() => _isUploading = false);
        DialogHelper.showErrorDialog(context, 'Failed to process image: ${e.toString()}');
      }
    }
  }

  void _showErrorDialog(String errorMessage) {
    DialogHelper.showErrorDialog(context, errorMessage);
  }

  void _showResultDialog(String prediction, double confidence) {
    Color color;
    IconData icon;
    String title;
    
    if (prediction == 'Abnormal' || prediction == 'Ulcer') {
      color = AppTheme.warning;
      icon = Icons.warning_rounded;
      title = 'Ulcer Signs Detected';
    } else if (prediction == 'Wound') {
      color = AppTheme.warning;
      icon = Icons.health_and_safety_rounded;
      title = 'Wound Signs Detected';
    } else {
      color = AppTheme.success;
      icon = Icons.check_circle_rounded;
      title = 'Healthy Results';
    }
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: AppTheme.surface,
        child: Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.1),
                ),
                child: Icon(icon, color: color, size: 36),
              ),
              const SizedBox(height: 24),
              Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('${(confidence * 100).toStringAsFixed(1)}% Confidence', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
              ),
              const SizedBox(height: 32),
              GradientButton(
                text: 'View Result Card',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      drawer: AppDrawer(
        username: _username,
        userEmail: _userEmail,
        userId: _userId,
        token: _token,
        currentRoute: RouteConstants.ulcer,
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
        title: const Text('ULCER SCAN'),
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
            if (_detectionResult != null) ...[
              const SizedBox(height: 24),
              _buildResultSection(),
            ],
            const SizedBox(height: 24),
            _buildMeasurementAction(),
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
              title: 'Scan Your Foot',
              subtitle: 'Ensure the image is clear and well-lit',
            ),
            const SizedBox(height: 24),
            
            // Image Preview Area
            GestureDetector(
              onTap: _selectedImage == null ? () => _pickImage(ImageSource.camera) : null,
              child: Container(
                width: double.infinity,
                height: 240,
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedImage != null ? AppTheme.primaryTeal : AppTheme.border,
                    width: 2,
                    style: _selectedImage != null ? BorderStyle.solid : BorderStyle.none,
                  ),
                ),
                child: _selectedImage == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined, size: 48, color: AppTheme.textPlaceholder),
                          SizedBox(height: 12),
                          Text('No image selected', style: TextStyle(color: AppTheme.textPlaceholder)),
                        ],
                      )
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.file(_selectedImage!, fit: BoxFit.cover),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: CircleAvatar(
                              backgroundColor: Colors.black.withValues(alpha: 0.5),
                              child: IconButton(
                                icon: const Icon(Icons.close, color: Colors.white, size: 20),
                                onPressed: () => setState(() => _selectedImage = null),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            if (_selectedImage == null) ...[
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      text: 'Gallery',
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: Icons.photo_library_outlined,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GradientButton(
                      text: 'Camera',
                      onPressed: () => _pickImage(ImageSource.camera),
                      icon: Icons.camera_alt_outlined,
                    ),
                  ),
                ],
              ),
            ] else if (_detectionResult == null) ...[
              GradientButton(
                text: 'Analyze Foot Scan',
                onPressed: () => _processImage(_selectedImage!),
                isLoading: _isUploading,
                icon: Icons.analytics_outlined,
              ),
            ] else ...[
              SecondaryButton(
                text: 'Take New Scan',
                onPressed: () => setState(() {
                  _selectedImage = null;
                  _detectionResult = null;
                }),
                icon: Icons.refresh_rounded,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultSection() {
    final prediction = _detectionResult!['prediction'] as String? ?? 'Normal';
    final confidence = (_detectionResult!['confidence'] as num? ?? 0.0).toDouble();
    
    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 200),
      child: ModernCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SectionHeader(
              title: 'Detection Result',
              subtitle: 'Our AI has processed your image',
            ),
            const SizedBox(height: 24),
            
            Row(
              children: [
                _buildResultChip(
                  prediction,
                  prediction == 'Abnormal' || prediction == 'Ulcer' || prediction == 'Wound' 
                    ? AppTheme.warning 
                    : AppTheme.success,
                ),
                const Spacer(),
                Text(
                  '${(confidence * 100).toStringAsFixed(1)}% Confidence',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _hasUlcer 
                  ? 'We have detected signs that may indicate a foot ulcer. It is important to consult a healthcare professional as soon as possible.'
                  : 'Your foot scan shows no immediate signs of ulcers. We recommend periodic checks to maintain foot health.',
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 13,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildMeasurementAction() {
    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 400),
      child: ModernCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SectionHeader(
              title: 'Next Step',
              subtitle: 'Proceed to get your foot measurements',
            ),
            const SizedBox(height: 24),
            GradientButton(
              text: 'Foot Measurement',
              onPressed: _navigateToMeasurement,
              icon: Icons.straighten_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
