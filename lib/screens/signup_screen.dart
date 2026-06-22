import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../helpers/dialog_helper.dart';
import '../helpers/app_theme.dart';
import '../helpers/navigation_service.dart';
import '../helpers/route_constants.dart';
import '../widgets/modern_widgets.dart';
import '../widgets/custom_text_field.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final AuthService _authService = AuthService();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  String? firstNameError;
  String? lastNameError;
  String? emailError;
  String? passwordError;
  String? confirmPasswordError;

  void _clearErrors() {
    setState(() {
      firstNameError = null;
      lastNameError = null;
      emailError = null;
      passwordError = null;
      confirmPasswordError = null;
    });
  }

  /// Navigate to login screen and clear the navigation stack
  /// This prevents unauthorized access to protected screens when pressing back
  void _navigateToLogin() {
    // Clear the entire navigation stack and push login screen
    // This ensures no protected screen remains in the stack
    Navigator.pushNamedAndRemoveUntil(
      context,
      RouteConstants.login,
      (route) => false, // Remove all previous routes
    );
  }

  void _handleSignup() async {
    FocusScope.of(context).unfocus();
    _clearErrors();
    
    // Validation
    bool hasError = false;
    
    if (firstNameController.text.trim().isEmpty) {
      setState(() {
        firstNameError = 'First name is required';
        hasError = true;
      });
    }
    
    if (lastNameController.text.trim().isEmpty) {
      setState(() {
        lastNameError = 'Last name is required';
        hasError = true;
      });
    }
    
    final email = emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        emailError = 'Email is required';
        hasError = true;
      });
    } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      setState(() {
        emailError = 'Please enter a valid email address';
        hasError = true;
      });
    }
    
    if (passwordController.text.isEmpty) {
      setState(() {
        passwordError = 'Password is required';
        hasError = true;
      });
    } else if (passwordController.text.length < 8) {
      setState(() {
        passwordError = 'Password must be at least 8 characters';
        hasError = true;
      });
    }
    
    if (confirmPasswordController.text.isEmpty) {
      setState(() {
        confirmPasswordError = 'Please confirm your password';
        hasError = true;
      });
    } else if (confirmPasswordController.text != passwordController.text) {
      setState(() {
        confirmPasswordError = 'Passwords do not match';
        hasError = true;
      });
    }
    
    if (hasError) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final result = await _authService.signup(
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        confirmPassword: confirmPasswordController.text,
      );
      
      setState(() {
        _isLoading = false;
      });
      
      if (result['success'] == true) {
        final message = result['message'] ?? 'Registration successful!';
        final userId = result['user_id'];
        
        DialogHelper.showSuccessDialog(context, message, onClose: () {
          String fullName = '${firstNameController.text.trim()} ${lastNameController.text.trim()}';
          String userEmail = emailController.text.trim();

          // FLOW B: Signup -> Personal Info uses NORMAL PUSH
          NavigationService.navigateTo(
            context,
            RouteConstants.personalInfo,
            userData: {
              'username': fullName,
              'userEmail': userEmail,
              'userId': userId,
            },
            replace: false, // Explicitly false for normal push
          );
        });
      } else {
        final errorMessage = result['error'] ?? result['message'] ?? 'Signup failed';
        DialogHelper.showErrorDialog(context, errorMessage);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      DialogHelper.showErrorDialog(context, 'Network error. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    onPressed: _navigateToLogin, // Always go to login screen
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                    tooltip: 'Back to Login',
                  ),
                ),
                Hero(
                  tag: 'app_logo',
                  child: Image.asset(
                    'assets/logo-removebg-preview.png',
                    height: 100,
                  ),
                ),
                const SizedBox(height: 24),
                AnimatedFadeSlideIn(
                  child: ModernCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(
                          title: 'Create Account',
                          subtitle: 'Join us to start your foot care journey',
                        ),
                        const SizedBox(height: 32),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'First Name',
                                controller: firstNameController,
                                prefixIcon: const Icon(Icons.person_outline, color: AppTheme.primaryTeal),
                                validator: (value) => firstNameError,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: CustomTextField(
                                label: 'Last Name',
                                controller: lastNameController,
                                prefixIcon: const Icon(Icons.person_outline, color: AppTheme.primaryTeal),
                                validator: (value) => lastNameError,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Email',
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: const Icon(Icons.email_outlined, color: AppTheme.primaryTeal),
                          validator: (value) => emailError,
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Password',
                          controller: passwordController,
                          obscureText: _obscurePassword,
                          prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primaryTeal),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              color: AppTheme.textSecondary,
                            ),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                          validator: (value) => passwordError,
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Confirm Password',
                          controller: confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primaryTeal),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              color: AppTheme.textSecondary,
                            ),
                            onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                          ),
                          textInputAction: TextInputAction.done,
                          validator: (value) => confirmPasswordError,
                        ),
                        const SizedBox(height: 32),
                        GradientButton(
                          text: 'Create Account',
                          onPressed: _handleSignup,
                          isLoading: _isLoading,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Already have an account? "),
                    GestureDetector(
                      onTap: _navigateToLogin, // Also use the same method here
                      child: const Text(
                        'Sign in',
                        style: TextStyle(
                          color: AppTheme.primaryTeal,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}