import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/app_drawer.dart';
import '../helpers/route_constants.dart';
import '../helpers/app_theme.dart';
import '../widgets/modern_widgets.dart';

class CareGuidanceScreen extends StatefulWidget {
  final String username;
  final String userEmail;
  final int? userId;
  final String? token;

  const CareGuidanceScreen({
    super.key,
    required this.username,
    required this.userEmail,
    this.userId,
    this.token,
  });

  @override
  State<CareGuidanceScreen> createState() => _CareGuidanceScreenState();
}

class _CareGuidanceScreenState extends State<CareGuidanceScreen> {
  late String _username;
  late String _userEmail;
  late int? _userId;
  late String? _token;

  @override
  void initState() {
    super.initState();
    _username = widget.username;
    _userEmail = widget.userEmail;
    _userId = widget.userId;
    _token = widget.token;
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
                const Text('Logout', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Are you sure you want to logout?', style: TextStyle(fontSize: 14), textAlign: TextAlign.center),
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
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: Colors.white),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      drawer: AppDrawer(
        username: _username,
        userEmail: _userEmail,
        userId: _userId,
        token: _token,
        currentRoute: RouteConstants.careGuidance,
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
        title: const Text('CARE GUIDANCE'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroBanner(),
            const SizedBox(height: 32),
            const _EmergencyBanner(),
            const SizedBox(height: 32),
            const SectionHeader(title: 'Daily Routine', subtitle: 'Prevention through consistent habits'),
            const SizedBox(height: 16),
            const _DailyCareList(),
            const SizedBox(height: 32),
            const SectionHeader(title: "Do's & Don'ts", subtitle: 'Best practices for diabetic health'),
            const SizedBox(height: 16),
            const Row(
              children: [
                Expanded(child: _DosDontsCard(isDos: true)),
                SizedBox(width: 16),
                Expanded(child: _DosDontsCard(isDos: false)),
              ],
            ),
            const SizedBox(height: 32),
            const SectionHeader(title: 'Warning Signs', subtitle: 'When to seek immediate care'),
            const SizedBox(height: 16),
            const _WarningSignsCard(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return AnimatedFadeSlideIn(
      child: ModernCard(
        color: AppTheme.primaryTeal,
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Step-by-Step Care',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Daily habits to keep your feet healthy and prevent complications.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
              child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 32),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmergencyBanner extends StatelessWidget {
  const _EmergencyBanner();

  @override
  Widget build(BuildContext context) {
    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 200),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.error.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.error.withValues(alpha: 0.2)),
        ),
        child: const Row(
          children: [
            Icon(Icons.emergency_rounded, color: AppTheme.error, size: 24),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Emergency Contact', style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.bold, fontSize: 14)),
                  SizedBox(height: 2),
                  Text('Contact your doctor immediately if you notice redness, swelling, or pus.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyCareList extends StatelessWidget {
  const _DailyCareList();

  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': Icons.wash_rounded, 'title': 'Cleanse', 'desc': 'Wash with lukewarm water daily.'},
      {'icon': Icons.visibility_rounded, 'title': 'Inspect', 'desc': 'Check for cuts or blisters.'},
      {'icon': Icons.water_drop_rounded, 'title': 'Moisturize', 'desc': 'Apply lotion (not between toes).'},
    ];

    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 300),
      child: ModernCard(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: items.map((item) => ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppTheme.primaryTeal.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(item['icon'] as IconData, color: AppTheme.primaryTeal, size: 20),
            ),
            title: Text(item['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(item['desc'] as String, style: const TextStyle(fontSize: 12)),
          )).toList(),
        ),
      ),
    );
  }
}

class _DosDontsCard extends StatelessWidget {
  final bool isDos;
  const _DosDontsCard({required this.isDos});

  @override
  Widget build(BuildContext context) {
    final color = isDos ? AppTheme.success : AppTheme.error;
    final items = isDos ? ['Check daily', 'Dry well', 'Right fit'] : ['No barefoot', 'No hot water', 'No tight socks'];

    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 400),
      child: ModernCard(
        padding: const EdgeInsets.all(16),
        color: color.withValues(alpha: 0.05),
        borderRadius: 16,
        child: Column(
          children: [
            Icon(isDos ? Icons.check_circle_outline : Icons.cancel_outlined, color: color, size: 24),
            const SizedBox(height: 12),
            Text(isDos ? 'DO' : "DON'T", style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 12),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(item, style: const TextStyle(fontSize: 12), textAlign: TextAlign.center),
            )),
          ],
        ),
      ),
    );
  }
}

class _WarningSignsCard extends StatelessWidget {
  const _WarningSignsCard();

  @override
  Widget build(BuildContext context) {
    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 500),
      child: ModernCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildWarningItem('Changes in color or temperature'),
            _buildWarningItem('Fluid drainage or foul odor'),
            _buildWarningItem('New sores or non-healing wounds'),
            _buildWarningItem('Tingling or loss of sensation'),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.warning, size: 18),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary))),
        ],
      ),
    );
  }
}
