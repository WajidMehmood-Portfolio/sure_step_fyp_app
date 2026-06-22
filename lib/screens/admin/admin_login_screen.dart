import 'package:flutter/material.dart';
import '../../helpers/dialog_helper.dart';
import '../../helpers/app_theme.dart';
import '../../helpers/navigation_service.dart';
import '../../helpers/route_constants.dart';
import '../../widgets/modern_widgets.dart';
import '../../widgets/custom_text_field.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _isFirstValidation = true;
  bool _isLoading = false;

  // Admin credentials (hardcoded)
  final String adminEmail = "admin@surestep.com";
  final String adminPassword = "admin123456";

  void _handleAdminLogin() async {
    FocusScope.of(context).unfocus();
    setState(() => _isFirstValidation = false);

    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final email = emailController.text.trim();
      final password = passwordController.text;

      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));

      setState(() => _isLoading = false);

      // Check admin credentials
      if (email == adminEmail && password == adminPassword) {
        DialogHelper.showSuccessDialog(context, "Admin Login Successful!");
        
        // FLOW D: Admin Login -> Admin Dashboard uses REPLACE
        NavigationService.pushReplacementTo(
          context,
          RouteConstants.adminDashboard,
        );
      } else {
        DialogHelper.showErrorDialog(
          context, 
          "Invalid admin credentials!\nPlease check your email and password."
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.secondaryNavy,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              children: [
                const Icon(
                  Icons.admin_panel_settings_rounded,
                  color: Colors.white,
                  size: 80,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Admin Portal',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.primaryLight.withValues(alpha: 0.5)),
                  ),
                  child: const Text(
                    'ADMIN ACCESS ONLY',
                    style: TextStyle(
                      color: AppTheme.primaryLight,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                AnimatedFadeSlideIn(
                  child: ModernCard(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(
                            title: 'Secure Sign In',
                            subtitle: 'Enter your administrative credentials',
                          ),
                          const SizedBox(height: 32),
                          CustomTextField(
                            label: 'Admin Email',
                            controller: emailController,
                            prefixIcon: const Icon(Icons.email_outlined, color: AppTheme.primaryTeal),
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (!_isFirstValidation) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter admin email';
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
                                  return 'Please enter password';
                                }
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 32),
                          GradientButton(
                            text: 'Admin Sign In',
                            onPressed: _handleAdminLogin,
                            isLoading: _isLoading,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Return to User Login',
                    style: TextStyle(color: Colors.white70),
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
