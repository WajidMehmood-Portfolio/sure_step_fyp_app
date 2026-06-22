import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/shoe_model.dart';
import '../../services/shoe_service.dart';
import '../../widgets/shoe_card.dart';
import '../../helpers/app_theme.dart';
import '../../widgets/modern_widgets.dart';
import 'shoe_detail_screen.dart';

class ShoeListScreen extends StatefulWidget {
  final String? username;
  final String? userEmail;
  final int? userId;
  final String? token;

  const ShoeListScreen({
    super.key,
    this.username,
    this.userEmail,
    this.userId,
    this.token,
  });

  @override
  State<ShoeListScreen> createState() => _ShoeListScreenState();
}

class _ShoeListScreenState extends State<ShoeListScreen> {
  final ShoeService _shoeService = ShoeService();

  List<Shoe> _allShoes = [];
  List<Shoe> _filteredShoes = [];
  bool _isLoading = true;
  String? _errorMessage;

  bool _hasUlcer = false;
  // ignore: unused_field
  String _userFootSize = 'Loading...';

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    if (widget.token == null || widget.token!.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Authentication required. Please login again.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _shoeService.getRecommendations(widget.token!);

      if (result['success'] == true) {
        setState(() {
          _allShoes = result['shoes'];
          _filteredShoes = _allShoes;
          _hasUlcer = result['has_ulcer'] ?? false;
          _userFootSize = result['foot_size'] ?? 'Not available';
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['error'] ?? 'Failed to load recommendations';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error. Please try again.';
        _isLoading = false;
      });
    }
  }

  /// Responsive horizontal padding based on screen width.
  double _horizontalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) return 12;
    if (width < 600) return 16;
    return 24;
  }

  /// Responsive column count: phones get 2, tablets get 3-4.
  int _crossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1000) return 4;
    if (width >= 700) return 3;
    return 2;
  }

  /// Calculate dynamic card height with generous buffer for all content
  double _cardExtent(BuildContext context, int crossAxisCount, double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    const crossAxisSpacing = 12.0;
    
    // Calculate card width
    final totalSpacing = (crossAxisCount - 1) * crossAxisSpacing + (horizontalPadding * 2);
    final cardWidth = (screenWidth - totalSpacing) / crossAxisCount;
    
    // Calculate height components:
    // - Image area (aspect ratio 1.1 means height = width / 1.1)
    final imageHeight = cardWidth / 1.1;
    
    // - Content area with generous buffer for text wrapping, badges, etc.
    final contentHeight = screenWidth < 360 ? 130.0 : 140.0;
    
    // Total height
    final calculatedHeight = imageHeight + contentHeight;
    
    // Ensure minimum height for very small screens
    final minimumHeight = screenHeight * 0.4;
    
    return calculatedHeight < minimumHeight ? minimumHeight : calculatedHeight;
  }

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
        title: const Text(
          'RECOMMENDATIONS',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: _loadRecommendations,
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.refresh_rounded, color: AppTheme.primaryTeal, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: AppLoadingIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded, size: 64, color: AppTheme.error.withValues(alpha: 0.5)),
              const SizedBox(height: 24),
              Text(
                'Oops!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 32),
              GradientButton(
                text: 'Try Again',
                onPressed: _loadRecommendations,
              ),
            ],
          ),
        ),
      );
    }

    if (_allShoes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.shopping_bag_outlined, size: 64, color: AppTheme.textPlaceholder),
              const SizedBox(height: 24),
              const SectionHeader(
                title: 'No Recommendations',
                subtitle: 'We couldn\'t find specific shoes for your profile yet.',
              ),
              const SizedBox(height: 32),
              GradientButton(
                text: 'Refresh List',
                onPressed: _loadRecommendations,
              ),
            ],
          ),
        ),
      );
    }

    final hPad = _horizontalPadding(context);
    final crossAxisCount = _crossAxisCount(context);
    final cardExtent = _cardExtent(context, crossAxisCount, hPad);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoBanner(),
                const SizedBox(height: 32),
                const SectionHeader(
                  title: 'Suggested for You',
                  subtitle: 'Shoes tailored to your foot health profile',
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 8),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: cardExtent,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final shoe = _filteredShoes[index];
                // Wrap in a container with explicit height to prevent overflow
                return SizedBox(
                  height: cardExtent,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: ShoeCard(
                      shoe: shoe,
                      hasUlcer: _hasUlcer,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ShoeDetailScreen(
                              shoe: shoe,
                              hasUlcer: _hasUlcer,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
              childCount: _filteredShoes.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    );
  }

  Widget _buildInfoBanner() {
    return AnimatedFadeSlideIn(
      child: ModernCard(
        color: _hasUlcer ? AppTheme.warning.withValues(alpha: 0.1) : AppTheme.primaryTeal.withValues(alpha: 0.1),
        padding: const EdgeInsets.all(16),
        borderRadius: 16,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _hasUlcer ? AppTheme.warning : AppTheme.primaryTeal,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _hasUlcer ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _hasUlcer ? 'Ulcer-Friendly Mode Active' : 'Regular Profile Mode',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _hasUlcer ? AppTheme.warning : AppTheme.primaryTeal,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Recommendations optimized for your health.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}