import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/profile_options_sheet.dart';
import '../widgets/app_drawer.dart';
import '../helpers/route_constants.dart';
import '../helpers/app_theme.dart';
import '../widgets/modern_widgets.dart';

class DashboardScreen extends StatefulWidget {
  final String? userEmail;
  final String? username;
  final int? userId;
  final String? token;

  const DashboardScreen({
    super.key,
    this.userEmail,
    this.username,
    this.userId,
    this.token,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  // ✅ Store all values properly
  late String _username;
  late String _userEmail;
  late int? _userId;
  late String? _token;

  @override
  void initState() {
    super.initState();

    // ✅ Extract from widget arguments with proper defaults
    _username = widget.username ?? 'User';
    _userEmail = widget.userEmail ?? '';
    _userId = widget.userId;
    _token = widget.token;

    // If username is generic, extract from email
    if ((_username == 'User' || _username.isEmpty) && _userEmail.contains('@')) {
      final emailPrefix = _userEmail.split('@')[0];
      if (emailPrefix.isNotEmpty) {
        _username = emailPrefix[0].toUpperCase() +
            (emailPrefix.length > 1 ? emailPrefix.substring(1) : '');
      }
    }

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _openProfileSheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProfileOptionsSheet(
        username: _username,
        userEmail: _userEmail,
        onLogout: _logout,
      ),
    );
  }

  void _logout() {
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: AppTheme.surface,
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.error.withValues(alpha: 0.1),
                  ),
                  child: const Icon(Icons.logout_rounded, color: AppTheme.error, size: 32),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Logout',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Are you sure you want to logout?',
                  style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        text: 'Cancel',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.error,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Logout'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateTo(String route) {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(
      context,
      route,
      arguments: {
        'username': _username,
        'userEmail': _userEmail,
        'userId': _userId,
        'token': _token,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      drawer: AppDrawer(
        username: _username,
        userEmail: _userEmail,
        userId: _userId,
        token: _token,
        currentRoute: RouteConstants.dashboard,
        onLogout: _logout,
      ),
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryTeal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.menu_rounded, color: AppTheme.primaryTeal, size: 20),
            ),
          ),
        ),
        title: const Text('SURE STEP'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: _openProfileSheet,
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_outline, color: AppTheme.primaryTeal, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _slideAnimation.value),
                child: child,
              );
            },
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGreetingHeader(),
                  const SizedBox(height: 24),
                  _buildReminderCard(),
                  const SizedBox(height: 32),
                  const SectionHeader(
                    title: 'Core Features',
                    subtitle: 'Select a tool to start your health check',
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureGrid(),
                  const SizedBox(height: 32),
                  const _Footer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hello,',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
        Text(
          _username,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontSize: 28,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildReminderCard() {
    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 200),
      child: ModernCard(
        padding: const EdgeInsets.all(20),
        color: AppTheme.primaryTeal,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.lightbulb_outline, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Today\'s Tip',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Regular foot checks can prevent up to 80% of ulcer complications.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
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

  Widget _buildFeatureGrid() {
    final features = [
      _FeatureData(
        title: 'Ulcer Scan',
        description: 'AI-powered detection',
        icon: Icons.health_and_safety_outlined,
        color: const Color(0xFFF43F5E), // Rose
        route: RouteConstants.ulcer,
      ),
      _FeatureData(
        title: 'Measurement',
        description: 'Precise foot sizing',
        icon: Icons.straighten_rounded,
        color: const Color(0xFF0EA5E9), // Sky Blue
        route: RouteConstants.measurement,
      ),
      _FeatureData(
        title: 'Shoes',
        description: 'Recommendations',
        icon: Icons.shopping_bag_outlined,
        color: const Color(0xFF10B981), // Emerald
        route: RouteConstants.shoeList,
      ),
      _FeatureData(
        title: 'Guidance',
        description: 'Care & recovery',
        icon: Icons.favorite_outline,
        color: const Color(0xFF8B5CF6), // Violet
        route: RouteConstants.careGuidance,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final feature = features[index];
        return AnimatedFadeSlideIn(
          delay: Duration(milliseconds: 300 + (index * 100)),
          child: _FeatureCard(
            data: feature,
            onTap: () => _navigateTo(feature.route),
          ),
        );
      },
    );
  }
}

class _FeatureData {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String route;

  _FeatureData({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.route,
  });
}

class _FeatureCard extends StatefulWidget {
  final _FeatureData data;
  final VoidCallback onTap;

  const _FeatureCard({required this.data, required this.onTap});

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: ModernCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.data.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(widget.data.icon, color: widget.data.color, size: 28),
              ),
              const SizedBox(height: 16),
              Text(
                widget.data.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.data.description,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        children: [
          Text(
            'Sure Step v1.0.0',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textPlaceholder,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Powered by AI Diagnostics',
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.textPlaceholder,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
