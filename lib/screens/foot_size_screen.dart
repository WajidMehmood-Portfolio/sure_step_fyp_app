import 'package:flutter/material.dart';
import '../helpers/app_theme.dart';
import '../helpers/navigation_service.dart';
import '../helpers/route_constants.dart';
import '../widgets/modern_widgets.dart';

class FootSizeScreen extends StatefulWidget {
  final String username;
  final String userEmail;
  final int? userId;
  final String? ageRange;
  final String? weightRange;

  const FootSizeScreen({
    super.key,
    required this.username,
    required this.userEmail,
    this.userId,
    this.ageRange,
    this.weightRange,
  });

  @override
  State<FootSizeScreen> createState() => _FootSizeScreenState();
}

class _FootSizeScreenState extends State<FootSizeScreen> {
  String? selectedSize;
  String? errorText;

  final Map<String, String> footSizes = {
    '24.5 - 25.0 cm': 'Very Small',
    '25.1 - 25.5 cm': 'Small',
    '25.6 - 26.0 cm': 'Small-Medium',
    '26.1 - 26.5 cm': 'Medium',
    '26.6 - 27.0 cm': 'Medium-Large',
    '27.1 - 27.5 cm': 'Large',
    '27.6 - 28.0 cm': 'Large',
    '28.1 - 28.5 cm': 'Very Large',
    '28.6 - 29.0 cm': 'Very Large',
    '29.1 - 29.6 cm': 'Extra Large',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Step 3: Foot Size'),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StepProgressIndicator(currentStep: 3, totalSteps: 4),
                      const SizedBox(height: 32),
                      const SectionHeader(
                        title: 'Foot Size',
                        subtitle: 'Select your foot size range for better shoe recommendations.',
                      ),
                      const SizedBox(height: 24),
                      
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: footSizes.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final key = footSizes.keys.elementAt(index);
                          final value = footSizes[key]!;
                          final isSelected = selectedSize == key;
                          
                          return InkWell(
                            onTap: () {
                              setState(() {
                                selectedSize = key;
                                errorText = null;
                              });
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected ? AppTheme.primaryTeal : AppTheme.border,
                                  width: isSelected ? 2 : 1,
                                ),
                                color: isSelected 
                                    ? AppTheme.primaryTeal.withValues(alpha: 0.05) 
                                    : AppTheme.surface,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          key,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          value,
                                          style: Theme.of(context).textTheme.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(Icons.check_circle, color: AppTheme.primaryTeal),
                                ],
                              ),
                            ),
                          );
                        },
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
                              text: 'Next',
                              onPressed: () {
                                if (selectedSize != null) {
                                  NavigationService.navigateTo(
                                    context,
                                    RouteConstants.activityInfo,
                                    userData: {
                                      'username': widget.username,
                                      'userEmail': widget.userEmail,
                                      'userId': widget.userId,
                                      'ageRange': widget.ageRange,
                                      'weightRange': widget.weightRange,
                                      'footSize': selectedSize,
                                    },
                                  );
                                } else {
                                  setState(() {
                                    errorText = 'Please select a foot size range';
                                  });
                                }
                              },
                              icon: Icons.arrow_forward,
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
