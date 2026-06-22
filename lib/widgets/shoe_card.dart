import 'package:flutter/material.dart';
import '../models/shoe_model.dart';
import '../helpers/app_theme.dart';
import 'modern_widgets.dart';

class ShoeCard extends StatelessWidget {
  final Shoe shoe;
  final bool hasUlcer;
  final VoidCallback onTap;

  const ShoeCard({
    super.key,
    required this.shoe,
    required this.hasUlcer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedFadeSlideIn(
      child: GestureDetector(
        onTap: onTap,
        child: ModernCard(
          padding: EdgeInsets.zero,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Responsive calculations based on available card width
              final cardWidth = constraints.maxWidth;
              final isSmallCard = cardWidth < 160;
              final contentPadding = isSmallCard ? 10.0 : 14.0;
              final nameFontSize = isSmallCard ? 12.0 : 14.0;
              final detailFontSize = isSmallCard ? 10.0 : 11.0;
              final badgeFontSize = isSmallCard ? 8.0 : 9.0;
              final iconSize = isSmallCard ? 10.0 : 12.0;
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min, // Critical: prevent unbounded height
                children: [
                  // Shoe Image - Flexible to adapt to available space
                  Flexible(
                    flex: 3,
                    child: AspectRatio(
                      aspectRatio: 1.1,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppTheme.background,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        child: Hero(
                          tag: 'shoe_${shoe.groupId}',
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                            child: Image.network(
                              shoe.getImageUrl(hasUlcer),
                              fit: BoxFit.contain,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const Center(child: AppLoadingIndicator());
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Icon(
                                    Icons.image_not_supported_outlined,
                                    size: 32,
                                    color: AppTheme.textPlaceholder,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  // Content Section - Fixed but flexible
                  Flexible(
                    flex: 2,
                    child: Padding(
                      padding: EdgeInsets.all(contentPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Badge with overflow protection
                          Flexible(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: isSmallCard ? 6 : 8,
                                vertical: isSmallCard ? 2 : 4,
                              ),
                              decoration: BoxDecoration(
                                color: hasUlcer 
                                    ? AppTheme.warning.withValues(alpha: 0.1) 
                                    : AppTheme.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  hasUlcer ? 'Ulcer Friendly' : 'Regular',
                                  style: TextStyle(
                                    color: hasUlcer ? AppTheme.warning : AppTheme.success,
                                    fontSize: badgeFontSize,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: isSmallCard ? 4 : 6),
                          
                          // Shoe Name with overflow protection
                          Flexible(
                            child: Text(
                              shoe.shoeName,
                              style: TextStyle(
                                fontSize: nameFontSize,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(height: isSmallCard ? 2 : 4),
                          
                          // Size Row with overflow protection
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.straighten,
                                  size: iconSize,
                                  color: AppTheme.textSecondary,
                                ),
                                SizedBox(width: isSmallCard ? 2 : 4),
                                Flexible(
                                  child: Text(
                                    shoe.sizeRange,
                                    style: TextStyle(
                                      fontSize: isSmallCard ? 10 : 12,
                                      color: AppTheme.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: isSmallCard ? 6 : 8),
                          
                          // View Details with overflow protection
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    'View Details',
                                    style: TextStyle(
                                      fontSize: detailFontSize,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryTeal,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                SizedBox(width: isSmallCard ? 2 : 4),
                                Icon(
                                  Icons.arrow_forward,
                                  size: iconSize,
                                  color: AppTheme.primaryTeal,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}