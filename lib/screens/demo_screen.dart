import 'package:flutter/material.dart';
import '../helpers/app_theme.dart';
import '../widgets/modern_widgets.dart';

class DemoScreen extends StatelessWidget {
  const DemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryTeal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: AppTheme.primaryTeal, size: 20),
          ),
        ),
        title: const Text('HOW TO USE'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroSection(),
            const SizedBox(height: 32),
            const SectionHeader(
              title: 'Getting Started',
              subtitle: 'Follow these steps for accurate diagnostics',
            ),
            const SizedBox(height: 16),
            _buildStepsList(),
            const SizedBox(height: 32),
            _buildProTips(),
            const SizedBox(height: 40),
            GradientButton(
              text: 'Got it, let\'s start!',
              onPressed: () => Navigator.pop(context),
              icon: Icons.check_circle_outline,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return AnimatedFadeSlideIn(
      child: ModernCard(
        color: AppTheme.surface,
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_circle_outline, size: 40, color: AppTheme.primaryTeal),
              ),
              const SizedBox(height: 24),
              const Text(
                'Tutorial Guide',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              const Text(
                'Master Sure Step in 5 minutes',
                style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepsList() {
    final steps = [
      {'title': 'Create Account', 'desc': 'Sign up with your basic details.', 'icon': Icons.person_add_outlined},
      {'title': 'Complete Profile', 'desc': 'Add weight and activity info for AI context.', 'icon': Icons.assignment_outlined},
      {'title': 'Scan Foot', 'desc': 'Take a clear, well-lit photo of your foot.', 'icon': Icons.camera_alt_outlined},
      {'title': 'AI Analysis', 'desc': 'Wait a few seconds for our AI to detect ulcers.', 'icon': Icons.analytics_outlined},
      {'title': 'Get Results', 'desc': 'Receive your size and health recommendations.', 'icon': Icons.check_circle_outline},
    ];

    return Column(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        return AnimatedFadeSlideIn(
          delay: Duration(milliseconds: 100 * (index + 1)),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(color: AppTheme.primaryTeal, shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(step['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(step['desc'] as String, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
                Icon(step['icon'] as IconData, color: AppTheme.primaryTeal.withValues(alpha: 0.3), size: 24),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildProTips() {
    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 600),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.primaryTeal.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.primaryTeal.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.lightbulb_outline, color: AppTheme.primaryTeal, size: 20),
                SizedBox(width: 8),
                Text('Pro Tips', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryTeal)),
              ],
            ),
            const SizedBox(height: 12),
            _buildTipItem('Use an A4 paper for measurement reference.'),
            _buildTipItem('Avoid shadows in your foot photos.'),
            _buildTipItem('Clean your camera lens before scanning.'),
          ],
        ),
      ),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check, size: 16, color: AppTheme.primaryTeal),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary))),
        ],
      ),
    );
  }
}
