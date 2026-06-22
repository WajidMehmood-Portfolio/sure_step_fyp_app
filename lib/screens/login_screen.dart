import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../helpers/dialog_helper.dart';
import '../helpers/app_theme.dart';
import '../helpers/navigation_service.dart';
import '../helpers/route_constants.dart';
import '../widgets/modern_widgets.dart';
import '../widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final AuthService _authService = AuthService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _isFirstValidation = true;
  bool _isLoading = false;

  void _handleLogin() async {
    FocusScope.of(context).unfocus();
    setState(() => _isFirstValidation = false);

    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final result = await _authService.login(
          email: emailController.text.trim(),
          password: passwordController.text,
        );

        setState(() => _isLoading = false);

        if (result['success'] == true) {
          final message = result['message'] ?? 'Login successful!';
          DialogHelper.showSuccessDialog(context, message);
          
          final token = result['token'] as String?;
          final userId = result['user_id'] as int?;
          final userEmail = emailController.text.trim();

          String username = result['username'] as String? ?? 'User';

          if (username == 'User' && userEmail.contains('@')) {
            final emailPrefix = userEmail.split('@')[0];
            if (emailPrefix.isNotEmpty) {
              username = emailPrefix[0].toUpperCase() +
                  (emailPrefix.length > 1 ? emailPrefix.substring(1) : '');
            }
          }
          
          NavigationService.pushReplacementTo(
            context,
            RouteConstants.dashboard,
            userData: {
              'userEmail': userEmail,
              'username': username,
              'userId': userId,
              'token': token,
            },
          );
        } else {
          final errorMessage = result['error'] ?? 'Login failed';
          DialogHelper.showErrorDialog(context, errorMessage);
        }
      } catch (e) {
        setState(() => _isLoading = false);
        DialogHelper.showErrorDialog(context, 'Network error. Please try again.');
      }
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
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Hero(
                  tag: 'app_logo',
                  child: Image.asset(
                    'assets/logo-removebg-preview.png',
                    height: 120,
                  ),
                ),
                const SizedBox(height: 32),
                AnimatedFadeSlideIn(
                  child: ModernCard(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(
                            title: 'Welcome Back',
                            subtitle: 'Sign in to continue your foot care journey',
                          ),
                          const SizedBox(height: 32),
                          CustomTextField(
                            label: 'Email Address',
                            controller: emailController,
                            hintText: 'Enter your email',
                            prefixIcon: const Icon(Icons.email_outlined, color: AppTheme.primaryTeal),
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (!_isFirstValidation) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your email';
                                }
                                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value.trim())) {
                                  return 'Please enter a valid email address';
                                }
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          CustomTextField(
                            label: 'Password',
                            controller: passwordController,
                            obscureText: _obscurePassword,
                            hintText: 'Enter your password',
                            prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primaryTeal),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                color: AppTheme.textSecondary,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            textInputAction: TextInputAction.done,
                            validator: (value) {
                              if (!_isFirstValidation) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your password';
                                }
                                if (value.length < 8) {
                                  return 'Password must be at least 8 characters';
                                }
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => Navigator.pushNamed(context, RouteConstants.forgotPassword),
                              child: const Text('Forgot password?'),
                            ),
                          ),
                          const SizedBox(height: 24),
                          GradientButton(
                            text: 'Sign In',
                            onPressed: _handleLogin,
                            isLoading: _isLoading,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account? "),
                    GestureDetector(
                      onTap: () => Navigator.pushReplacementNamed(context, RouteConstants.signup),
                      child: const Text(
                        'Sign up',
                        style: TextStyle(
                          color: AppTheme.primaryTeal,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: () => Navigator.pushNamed(context, RouteConstants.adminLogin),
                  icon: const Icon(Icons.admin_panel_settings, size: 18),
                  label: const Text('Admin Login'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
