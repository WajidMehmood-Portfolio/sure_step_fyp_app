import 'package:flutter/material.dart';
import '../helpers/app_theme.dart';
import 'modern_widgets.dart';

class UlcerCard extends StatelessWidget {
  final bool hasUlcer;
  final double? confidence;
  final String? prediction;
  final VoidCallback onToggle;
  final VoidCallback onNext;
  final Map<String, dynamic>? detailedResult;

  const UlcerCard({
    super.key,
    required this.hasUlcer,
    this.confidence,
    this.prediction,
    required this.onToggle,
    required this.onNext,
    this.detailedResult,
  });

  @override
  Widget build(BuildContext context) {
    final Color statusColor = hasUlcer ? AppTheme.warning : AppTheme.success;
    final String statusText = prediction ?? (hasUlcer ? 'Ulcer Detected' : 'No Ulcer Detected');
    final String description = hasUlcer 
        ? 'We detected potential signs of a foot ulcer. Please consult a healthcare professional for a clinical diagnosis.'
        : 'Great news! Our AI did not detect any signs of foot ulcers in the uploaded image.';
    final IconData statusIcon = hasUlcer ? Icons.warning_amber_rounded : Icons.check_circle_outline;
    
    return AnimatedFadeSlideIn(
      child: ModernCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(statusIcon, color: statusColor, size: 28),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Analysis Result',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                if (confidence != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${(confidence! * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            Center(
              child: Column(
                children: [
                  Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: statusColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      hasUlcer 
                          ? 'Recommendation: Seek professional medical advice.' 
                          : 'Recommendation: Continue regular monitoring.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            GradientButton(
              text: 'View Full Report',
              onPressed: onNext,
              icon: Icons.description_outlined,
            ),
            
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    text: 'Recalibrate',
                    onPressed: onToggle,
                    icon: Icons.refresh_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SecondaryButton(
                    text: 'Share',
                    onPressed: () {
                      // Logic remains same (none in original)
                    },
                    icon: Icons.share_outlined,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
