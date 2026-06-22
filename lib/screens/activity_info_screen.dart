import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../helpers/dialog_helper.dart';
import '../helpers/app_theme.dart';
import '../helpers/navigation_service.dart';
import '../helpers/route_constants.dart';
import '../widgets/modern_widgets.dart';

class ActivityInfoScreen extends StatefulWidget {
  final String username;
  final String userEmail;
  final int? userId;
  final String? ageRange;
  final String? weightRange;
  final String? footSize;

  const ActivityInfoScreen({
    super.key,
    required this.username,
    required this.userEmail,
    this.userId,
    this.ageRange,
    this.weightRange,
    this.footSize,
  });

  @override
  State<ActivityInfoScreen> createState() => _ActivityInfoScreenState();
}

class _ActivityInfoScreenState extends State<ActivityInfoScreen> {
  String? selectedActivity;
  String? errorText;
  bool _isLoading = false;

  final AuthService _authService = AuthService();

  final List<String> activityOptions = [
    'Walking',
    'Running',
    'Standing',
    'Playing',
    'Other',
  ];

  Future<void> _saveUserInfo() async {
    if (selectedActivity == null) {
      setState(() {
        errorText = 'Please select your primary activity';
      });
      return;
    }

    if (widget.userId == null) {
      DialogHelper.showErrorDialog(context, 'User ID is missing. Please try signing up again.');
      return;
    }

    if (widget.ageRange == null || widget.weightRange == null || widget.footSize == null) {
      DialogHelper.showErrorDialog(context, 'Missing information. Please go back and fill all details.');
      return;
    }

    setState(() {
      _isLoading = true;
      errorText = null;
    });

    try {
      final result = await _authService.saveUserInfo(
        userId: widget.userId!,
        ageRange: widget.ageRange!,
        weightRange: widget.weightRange!,
        footSizeRange: widget.footSize!,
        purpose: selectedActivity!,
      );

      setState(() {
        _isLoading = false;
      });

      if (result['success'] == true) {
        // ---------------------------------------------------------------
        // FIX: /api/signup and /api/signup/info NEVER return a JWT token.
        // Only /api/login returns one. Sending the user straight to the
        // Dashboard here means AuthService.getToken() is null/empty, so
        // every protected API call from the Dashboard fails with
        // "Unauthorized token".
        //
        // FLOW B (corrected): Final onboarding step -> LOGIN screen
        // (stack cleared, so back from Login exits the app, same as
        // before). The user logs in once with the credentials they just
        // created, /api/login returns a real token, and THAT token is
        // what carries them into the Dashboard.
        // ---------------------------------------------------------------
        DialogHelper.showSuccessDialog(
          context,
          result['message'] ?? 'Profile completed successfully! Please log in to continue.',
          onClose: () {
            NavigationService.pushAndClearStackTo(
              context,
              RouteConstants.login,
              userData: {
                // Optional: if login_screen.dart accepts a pre-fill value
                // (e.g. an `initialEmail` / `prefilledEmail` field), pass
                // it here so the user doesn't have to retype their email.
                // If login_screen.dart doesn't read this key, it is simply
                // ignored and nothing breaks.
                'email': widget.userEmail,
                'username': widget.username,
              },
            );
          },
        );

        // ---------------------------------------------------------------
        // OPTION B (alternative, NOT enabled): AUTO-LOGIN instead of
        // redirecting to the Login screen.
        //
        // If you'd rather skip the login screen entirely, you would need
        // to:
        //   1. Add a `password` field to SignupScreen and thread it as a
        //      constructor parameter through PersonalInfoScreen ->
        //      WeightInfoScreen -> FootSizeScreen -> ActivityInfoScreen
        //      (4 extra `final String password;` fields).
        //   2. Here, after the success block above, call:
        //        final loginResult = await _authService.login(
        //          email: widget.userEmail,
        //          password: widget.password, // newly threaded field
        //        );
        //   3. If loginResult['success'] == true, use loginResult['token']
        //      and loginResult['user_id'] when navigating to
        //      RouteConstants.dashboard via pushAndClearStackTo.
        //   4. If login fails for any reason, fall back to redirecting to
        //      RouteConstants.login (as in Option A above) so the user is
        //      never stuck.
        //
        // This is left commented out because it requires changes to
        // multiple other screens (signup_screen.dart,
        // personal_info_screen.dart, weight_info_screen.dart,
        // foot_size_screen.dart) and auth_service.dart's login signature,
        // which were not provided.
        // ---------------------------------------------------------------
      } else {
        DialogHelper.showErrorDialog(context, result['error'] ?? 'Failed to save information');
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
      appBar: AppBar(
        title: const Text('Step 4: Activity'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: _isLoading ? null : () => Navigator.pop(context),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StepProgressIndicator(currentStep: 4, totalSteps: 4),
                      const SizedBox(height: 32),
                      const SectionHeader(
                        title: 'Primary Activity',
                        subtitle: 'Select your primary activity for personalized footwear support.',
                      ),
                      const SizedBox(height: 24),

                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: activityOptions.map((activity) {
                          final isSelected = selectedActivity == activity;
                          return ChoiceChip(
                            label: Text(activity),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (_isLoading) return;
                              setState(() {
                                selectedActivity = selected ? activity : null;
                                errorText = null;
                              });
                            },
                            selectedColor: AppTheme.primaryTeal,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppTheme.textPrimary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            backgroundColor: AppTheme.surface,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isSelected ? AppTheme.primaryTeal : AppTheme.border,
                              ),
                            ),
                            showCheckmark: false,
                          );
                        }).toList(),
                      ),

                      if (errorText != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          errorText!,
                          style: const TextStyle(color: AppTheme.error, fontSize: 13),
                        ),
                      ],

                      const SizedBox(height: 40),
                      Row(
                        children: [
                          Expanded(
                            child: SecondaryButton(
                              text: 'Back',
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: GradientButton(
                              text: 'Finish',
                              onPressed: _isLoading ? null : _saveUserInfo,
                              isLoading: _isLoading,
                              icon: Icons.check_circle_outline,
                            ),
                          ),
                        ],
                      ),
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
}