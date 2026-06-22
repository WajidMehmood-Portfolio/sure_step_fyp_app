import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/shoe_model.dart';
import '../../helpers/dialog_helper.dart';
import '../../helpers/app_theme.dart';
import '../../widgets/modern_widgets.dart';

class ShoeDetailScreen extends StatefulWidget {
  final Shoe shoe;
  final bool hasUlcer;

  const ShoeDetailScreen({
    super.key,
    required this.shoe,
    required this.hasUlcer,
  });

  @override
  State<ShoeDetailScreen> createState() => _ShoeDetailScreenState();
}

class _ShoeDetailScreenState extends State<ShoeDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(),
          _buildContent(),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppTheme.surface,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.8),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_rounded, color: AppTheme.textPrimary, size: 20),
        ),
      ),
      actions: [
        IconButton(
          onPressed: _shareShoeDetails,
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.share_outlined, color: AppTheme.textPrimary, size: 20),
          ),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Hero(
          tag: 'shoe_${widget.shoe.groupId}',
          child: Container(
            color: AppTheme.surface,
            child: Image.network(
              widget.shoe.getImageUrl(widget.hasUlcer),
              fit: BoxFit.contain,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(child: AppLoadingIndicator());
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return SliverPadding(
      padding: const EdgeInsets.all(24),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          AnimatedFadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildSpecs(),
                const SizedBox(height: 24),
                const SectionHeader(title: 'About this Shoe'),
                const SizedBox(height: 12),
                Text(
                  widget.shoe.shoeDetails,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppTheme.textSecondary,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 40),
                _buildPurchaseAction(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: widget.hasUlcer 
                    ? AppTheme.warning.withValues(alpha: 0.1) 
                    : AppTheme.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.hasUlcer ? 'ULCER FRIENDLY' : 'REGULAR PROFILE',
                style: TextStyle(
                  color: widget.hasUlcer ? AppTheme.warning : AppTheme.success,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          widget.shoe.shoeName,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28),
        ),
      ],
    );
  }

  Widget _buildSpecs() {
    return ModernCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          _buildSpecItem(Icons.straighten_outlined, 'Size Range', widget.shoe.sizeRange),
          Container(width: 1, height: 40, color: AppTheme.border),
          _buildSpecItem(Icons.category_outlined, 'Category', widget.hasUlcer ? 'Orthopedic' : 'Casual'),
        ],
      ),
    );
  }

  Widget _buildSpecItem(IconData icon, String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primaryTeal, size: 20),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildPurchaseAction() {
    final buyUrl = widget.shoe.getBuyUrl(widget.hasUlcer);
    final hasValidUrl = buyUrl != null && 
                        buyUrl.isNotEmpty && 
                        buyUrl != 'Buy Now' &&
                        buyUrl != 'View Image';

    return Column(
      children: [
        GradientButton(
          text: hasValidUrl ? 'Purchase Now' : 'Link Not Available',
          onPressed: hasValidUrl ? () => _launchURL(buyUrl) : null,
          icon: Icons.shopping_cart_outlined,
        ),
        const SizedBox(height: 12),
        const Text(
          'You will be redirected to the store page',
          style: TextStyle(fontSize: 12, color: AppTheme.textPlaceholder),
        ),
      ],
    );
  }

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          DialogHelper.showErrorDialog(context, 'Could not open the store link.');
        }
      }
    } catch (e) {
      if (mounted) {
        DialogHelper.showErrorDialog(context, 'An error occurred while opening the link.');
      }
    }
  }

  void _shareShoeDetails() async {
    final buyUrl = widget.shoe.getBuyUrl(widget.hasUlcer);
    final shareText = '''
👟 Check out this shoe from Sure Step!

Name: ${widget.shoe.shoeName}
Category: ${widget.hasUlcer ? 'Ulcer Friendly' : 'Regular'}
Size: ${widget.shoe.sizeRange}

${hasUrl(buyUrl) ? 'Buy it here: $buyUrl' : ''}
    ''';
    
    await Clipboard.setData(ClipboardData(text: shareText));
    if (mounted) {
      DialogHelper.showSuccessDialog(context, 'Details copied to clipboard!');
    }
  }

  bool hasUrl(String? url) {
    return url != null && url.isNotEmpty && url != 'Buy Now' && url != 'View Image';
  }
}
