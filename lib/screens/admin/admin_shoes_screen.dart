import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sure_step/services/admin_service.dart';
import 'package:sure_step/screens/admin/admin_shoe_form_screen.dart';
import '../../helpers/app_theme.dart';
import '../../helpers/ui_helpers.dart';
import '../../widgets/modern_widgets.dart';

class AdminShoesScreen extends StatefulWidget {
  const AdminShoesScreen({super.key});

  @override
  State<AdminShoesScreen> createState() => _AdminShoesScreenState();
}

class _AdminShoesScreenState extends State<AdminShoesScreen> {
  final AdminService _adminService = AdminService();
  List<dynamic> _shoes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadShoes();
  }

  Future<void> _loadShoes() async {
    setState(() => _isLoading = true);
    final result = await _adminService.getShoes();
    if (result['success'] == true) {
      setState(() {
        _shoes = result['data'];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      if (mounted) {
        showModernSnackBar(context, result['error'] ?? 'Failed to load shoes', isError: true);
      }
    }
  }

  Future<void> _deleteShoe(int shoeId) async {
    HapticFeedback.heavyImpact();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppTheme.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.delete_outline_rounded, color: AppTheme.error, size: 32),
              ),
              const SizedBox(height: 16),
              const Text(
                'Remove Shoe',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to remove this shoe from the catalog?',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      text: 'Cancel',
                      onPressed: () => Navigator.pop(context, false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.error,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text(
                        'Remove',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      final result = await _adminService.deleteShoe(shoeId);
      if (result['success'] == true) {
        _loadShoes();
        if (mounted) {
          showModernSnackBar(context, 'Shoe removed successfully');
        }
      } else {
        setState(() => _isLoading = false);
        if (mounted) {
          showModernSnackBar(context, result['error'] ?? 'Failed to remove shoe', isError: true);
        }
      }
    }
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
          'SHOE CATALOG',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryTeal.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AdminShoeFormScreen()),
            ).then((_) => _loadShoes());
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add_shopping_cart_rounded, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: AppLoadingIndicator())
            : _shoes.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: _loadShoes,
                    color: AppTheme.primaryTeal,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(24),
                      physics: const BouncingScrollPhysics(),
                      itemCount: _shoes.length,
                      itemBuilder: (context, index) {
                        final shoe = _shoes[index];
                        return AnimatedFadeSlideIn(
                          delay: Duration(milliseconds: index * 50),
                          child: _buildShoeListItem(shoe),
                        );
                      },
                    ),
                  ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: AppTheme.textPlaceholder),
          SizedBox(height: 24),
          SectionHeader(
            title: 'Empty Catalog',
            subtitle: 'Add medical footwear to the database',
          ),
        ],
      ),
    );
  }

  Widget _buildShoeListItem(dynamic shoe) {
    // Get responsive values based on screen width
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final horizontalPadding = isSmallScreen ? 8.0 : 12.0;
    final imageSize = isSmallScreen ? 44.0 : 56.0;
    final titleFontSize = isSmallScreen ? 12.0 : 14.0;
    final subtitleFontSize = isSmallScreen ? 10.0 : 12.0;
    final tagFontSize = isSmallScreen ? 7.0 : 9.0;
    final iconSize = isSmallScreen ? 20.0 : 24.0;
    final buttonPadding = isSmallScreen ? 4.0 : 8.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ModernCard(
        padding: EdgeInsets.all(horizontalPadding),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Leading Image with fixed size
              Container(
                width: imageSize,
                height: imageSize,
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: shoe['ulcer_image_url'] != null && 
                          shoe['ulcer_image_url'].toString().startsWith('http')
                      ? Image.network(
                          shoe['ulcer_image_url'],
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.image_not_supported_outlined,
                            size: 24,
                          ),
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            );
                          },
                        )
                      : const Icon(
                          Icons.inventory_2_outlined,
                          color: AppTheme.textPlaceholder,
                          size: 24,
                        ),
                ),
              ),
              SizedBox(width: isSmallScreen ? 8 : 12),
              
              // Middle Content - Expanded to take available space
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Shoe Name
                    Text(
                      shoe['shoe_name'] ?? 'Unnamed Shoe',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                        fontSize: titleFontSize,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: isSmallScreen ? 2 : 4),
                    
                    // Size Range
                    Text(
                      'Size Range: ${shoe['size_range'] ?? 'N/A'}',
                      style: TextStyle(
                        fontSize: subtitleFontSize,
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: isSmallScreen ? 2 : 4),
                    
                    // Tags Row - Wrapped to prevent overflow
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        _buildTag(
                          shoe['ulcer_buy_url'] != null ? 'Ulcer Link' : 'No Ulcer Link',
                          AppTheme.primaryTeal,
                          tagFontSize,
                        ),
                        _buildTag(
                          shoe['nonulcer_buy_url'] != null ? 'Regular Link' : 'No Regular Link',
                          AppTheme.accentBlue,
                          tagFontSize,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Trailing Action Buttons
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Edit Button
                  SizedBox(
                    width: iconSize + buttonPadding * 2,
                    height: iconSize + buttonPadding * 2,
                    child: IconButton(
                      icon: Icon(
                        Icons.edit_note_rounded,
                        color: AppTheme.accentBlue,
                        size: iconSize,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AdminShoeFormScreen(shoe: shoe),
                          ),
                        ).then((_) => _loadShoes());
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 2 : 4),
                  
                  // Delete Button
                  SizedBox(
                    width: iconSize + buttonPadding * 2,
                    height: iconSize + buttonPadding * 2,
                    child: IconButton(
                      icon: Icon(
                        Icons.delete_sweep_rounded,
                        color: AppTheme.error,
                        size: iconSize,
                      ),
                      onPressed: () => _deleteShoe(shoe['id']),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(String label, Color color, double fontSize) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: fontSize * 0.7,
        vertical: fontSize * 0.25,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: color,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}