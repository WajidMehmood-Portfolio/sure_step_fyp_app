import 'package:flutter/material.dart';
import '../helpers/app_theme.dart';
import '../helpers/navigation_service.dart';
import '../helpers/route_constants.dart';
import '../widgets/modern_widgets.dart';

class PersonalInfoScreen extends StatefulWidget {
  final String username;
  final String userEmail;
  final int? userId;

  const PersonalInfoScreen({
    super.key,
    required this.username,
    required this.userEmail,
    this.userId,
  });

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  String? selectedAge;
  String? errorText;

  final List<String> ageOptions = [
    '13-17',
    '18-25',
    '26-35',
    '36-45',
    '46-55',
    '56-65',
    '66-80',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Step 1: Age'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedFadeSlideIn(
                child: ModernCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StepProgressIndicator(currentStep: 1, totalSteps: 4),
                      const SizedBox(height: 32),
                      SectionHeader(
                        title: 'Welcome, ${widget.username}!',
                        subtitle: 'Please select your age range to help us personalize your experience.',
                      ),
                      const SizedBox(height: 24),
                      
                      // Age Selection Grid/Wrap
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: ageOptions.map((age) {
                          final isSelected = selectedAge == age;
                          return ChoiceChip(
                            label: Text(age),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                selectedAge = selected ? age : null;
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
                      GradientButton(
                        text: 'Continue',
                        onPressed: () {
                          if (selectedAge != null) {
                            NavigationService.navigateTo(
                              context,
                              RouteConstants.weightInfo,
                              userData: {
                                'username': widget.username,
                                'userEmail': widget.userEmail,
                                'userId': widget.userId,
                                'ageRange': selectedAge,
                              },
                            );
                          } else {
                            setState(() {
                              errorText = 'Please select an age range';
                            });
                          }
                        },
                        icon: Icons.arrow_forward,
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
