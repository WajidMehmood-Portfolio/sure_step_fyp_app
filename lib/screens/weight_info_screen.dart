import 'package:flutter/material.dart';
import '../helpers/app_theme.dart';
import '../helpers/navigation_service.dart';
import '../helpers/route_constants.dart';
import '../widgets/modern_widgets.dart';

class WeightInfoScreen extends StatefulWidget {
  final String username;
  final String userEmail;
  final int? userId;
  final String? ageRange;

  const WeightInfoScreen({
    super.key,
    required this.username,
    required this.userEmail,
    this.userId,
    this.ageRange,
  });

  @override
  State<WeightInfoScreen> createState() => _WeightInfoScreenState();
}

class _WeightInfoScreenState extends State<WeightInfoScreen> {
  String? selectedWeight;
  String? errorText;

  final List<String> weightOptions = [
    '30-40 kg',
    '41-50 kg',
    '51-60 kg',
    '61-70 kg',
    '71-80 kg',
    '81-90 kg',
    '91-100 kg',
    '101-110 kg',
    '111-120 kg',
    '121-130 kg',
    '131-140 kg',
    '141-150 kg',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Step 2: Weight'),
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
                      const StepProgressIndicator(currentStep: 2, totalSteps: 4),
                      const SizedBox(height: 32),
                      const SectionHeader(
                        title: 'Weight Information',
                        subtitle: 'Select your weight range for accurate measurement results.',
                      ),
                      const SizedBox(height: 24),
                      
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: weightOptions.map((weight) {
                          final isSelected = selectedWeight == weight;
                          return ChoiceChip(
                            label: Text(weight),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                selectedWeight = selected ? weight : null;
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
                              text: 'Next',
                              onPressed: () {
                                if (selectedWeight != null) {
                                  NavigationService.navigateTo(
                                    context,
                                    RouteConstants.footSize,
                                    userData: {
                                      'username': widget.username,
                                      'userEmail': widget.userEmail,
                                      'userId': widget.userId,
                                      'weightRange': selectedWeight,
                                      'ageRange': widget.ageRange,
                                    },
                                  );
                                } else {
                                  setState(() {
                                    errorText = 'Please select a weight range';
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
