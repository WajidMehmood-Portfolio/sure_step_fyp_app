import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../helpers/dialog_helper.dart';
import '../helpers/app_theme.dart';
import '../widgets/modern_widgets.dart';
import '../widgets/custom_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final AuthService _authService = AuthService();

  // Step tracking
  int _currentStep = 0;

  // Controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // Password visibility
  bool _newPasswordVisible = false;
  bool _confirmPasswordVisible = false;

  // State
  bool _isLoading = false;
  String? _emailError;
  String? _tokenError;
  String? _newPasswordError;
  String? _confirmPasswordError;

  Widget _buildStepIndicator() {
    return StepProgressIndicator(
      currentStep: _currentStep + 1,
      totalSteps: 3,
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildEmailStep();
      case 1:
        return _buildVerifyStep();
      case 2:
        return _buildResetStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildEmailStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Enter Email',
          subtitle: 'We will send a 6-digit verification code to your email.',
        ),
        const SizedBox(height: 24),
        CustomTextField(
          label: 'Email Address',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: const Icon(Icons.email_outlined, color: AppTheme.primaryTeal),
          validator: (value) => _emailError,
        ),
      ],
    );
  }

  Widget _buildVerifyStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Verify Code',
          subtitle: 'Enter the 6-digit code sent to your email.',
        ),
        const SizedBox(height: 24),
        CustomTextField(
          label: 'Verification Code',
          controller: _tokenController,
          keyboardType: TextInputType.number,
          prefixIcon: const Icon(Icons.pin_outlined, color: AppTheme.primaryTeal),
          validator: (value) => _tokenError,
          onChanged: (value) {
            if (value.length == 6) {
              _onStepContinue();
            }
          },
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.warning.withValues(alpha: 0.2)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: AppTheme.warning, size: 20),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'The code expires in 10 minutes. Check your spam folder if you don\'t see it.',
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResetStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Reset Password',
          subtitle: 'Create a strong new password for your account.',
        ),
        const SizedBox(height: 24),
        CustomTextField(
          label: 'New Password',
          controller: _newPasswordController,
          obscureText: !_newPasswordVisible,
          prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primaryTeal),
          suffixIcon: IconButton(
            icon: Icon(
              _newPasswordVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: AppTheme.textSecondary,
            ),
            onPressed: () => setState(() => _newPasswordVisible = !_newPasswordVisible),
          ),
          validator: (value) => _newPasswordError,
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: 'Confirm Password',
          controller: _confirmPasswordController,
          obscureText: !_confirmPasswordVisible,
          prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primaryTeal),
          suffixIcon: IconButton(
            icon: Icon(
              _confirmPasswordVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: AppTheme.textSecondary,
            ),
            onPressed: () => setState(() => _confirmPasswordVisible = !_confirmPasswordVisible),
          ),
          textInputAction: TextInputAction.done,
          validator: (value) => _confirmPasswordError,
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        GradientButton(
          text: _currentStep == 2 ? 'Reset Password' : 'Continue',
          onPressed: _isLoading ? null : _onStepContinue,
          isLoading: _isLoading,
        ),
        if (_currentStep > 0) ...[
          const SizedBox(height: 12),
          SecondaryButton(
            text: 'Back',
            onPressed: _onStepCancel,
          ),
        ],
      ],
    );
  }

  void _onStepContinue() {
    FocusScope.of(context).unfocus();
    if (_currentStep == 0) _handleStep1();
    if (_currentStep == 1) _handleStep2();
    if (_currentStep == 2) _handleStep3();
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _handleStep1() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      setState(() => _emailError = 'Please enter a valid email address');
      return;
    }
    setState(() => _isLoading = true);
    try {
      final result = await _authService.forgotPassword(email);
      setState(() => _isLoading = false);
      if (result['success'] == true) {
        DialogHelper.showSuccessDialog(context, result['message'] ?? 'Code sent!');
        setState(() => _currentStep = 1);
      } else {
        DialogHelper.showErrorDialog(context, result['error'] ?? 'Failed to send code');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      DialogHelper.showErrorDialog(context, 'Network error. Please try again.');
    }
  }

  Future<void> _handleStep2() async {
    final email = _emailController.text.trim();
    final token = _tokenController.text.trim();
    if (token.length != 6) {
      setState(() => _tokenError = 'Code must be 6 digits');
      return;
    }
    setState(() => _isLoading = true);
    try {
      final result = await _authService.verifyResetToken(email: email, token: token);
      setState(() => _isLoading = false);
      if (result['success'] == true) {
        DialogHelper.showSuccessDialog(context, result['message'] ?? 'Verified!');
        setState(() => _currentStep = 2);
      } else {
        DialogHelper.showErrorDialog(context, result['error'] ?? 'Invalid code');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      DialogHelper.showErrorDialog(context, 'Verification failed.');
    }
  }

  Future<void> _handleStep3() async {
    final email = _emailController.text.trim();
    final token = _tokenController.text.trim();
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (newPassword.length < 8) {
      setState(() => _newPasswordError = 'Minimum 8 characters');
      return;
    }
    if (confirmPassword != newPassword) {
      setState(() => _confirmPasswordError = 'Passwords do not match');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await _authService.resetPassword(
        email: email,
        token: token,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      setState(() => _isLoading = false);
      if (result['success'] == true) {
        DialogHelper.showSuccessDialog(
          context,
          result['message'] ?? 'Password reset!',
          onClose: () {
            // FLOW C: Reset -> Login (Pop back to login)
            Navigator.pop(context);
          },
        );
      } else {
        DialogHelper.showErrorDialog(context, result['error'] ?? 'Reset failed.');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      DialogHelper.showErrorDialog(context, 'Reset failed.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Reset Password'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              AnimatedFadeSlideIn(
                child: ModernCard(
                  child: Column(
                    children: [
                      _buildStepIndicator(),
                      const SizedBox(height: 32),
                      _buildStepContent(),
                      const SizedBox(height: 32),
                      _buildActionButtons(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
