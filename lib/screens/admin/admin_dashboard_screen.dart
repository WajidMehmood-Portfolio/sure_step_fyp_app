import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sure_step/services/admin_service.dart';
import 'package:sure_step/screens/admin/admin_users_screen.dart';
import 'package:sure_step/screens/admin/admin_shoes_screen.dart';
import '../../helpers/app_theme.dart';
import '../../widgets/modern_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AdminService _adminService = AdminService();
  int _totalUsers = 0;
  int _totalShoes = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    try {
      final usersResult = await _adminService.getUsers();
      if (usersResult['success'] == true) {
        _totalUsers = (usersResult['data'] as List).length;
      }
    } catch (e) {
      debugPrint('Error loading users count: $e');
    }

    try {
      final shoesResult = await _adminService.getShoes();
      if (shoesResult['success'] == true) {
        _totalShoes = (shoesResult['data'] as List).length;
      }
    } catch (e) {
      debugPrint('Error loading shoes count: $e');
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _showLogoutDialog() {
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
                  'Exit Admin Portal',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Are you sure you want to exit the administrative dashboard?',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppTheme.surface,
        elevation: 0,
        centerTitle: true,
        title: const Text('ADMIN PANEL'),
        actions: [
          IconButton(
            onPressed: _loadDashboardData,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryTeal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.refresh_rounded, color: AppTheme.primaryTeal, size: 20),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: _showLogoutDialog,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.logout_rounded, color: AppTheme.error, size: 20),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: AppLoadingIndicator())
            : RefreshIndicator(
                onRefresh: _loadDashboardData,
                color: AppTheme.primaryTeal,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeHeader(),
                      const SizedBox(height: 32),
                      _buildStatsRow(),
                      const SizedBox(height: 32),
                      const SectionHeader(
                        title: 'Administrative Tasks',
                        subtitle: 'Manage your application data',
                      ),
                      const SizedBox(height: 16),
                      _buildActionTiles(),
                      const SizedBox(height: 40),
                      _buildSystemStatus(),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return AnimatedFadeSlideIn(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'System Control',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.textSecondary),
          ),
          Text(
            'Welcome, Administrator',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28, height: 1.2),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 200),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              label: 'Total Users',
              count: _totalUsers.toString(),
              icon: Icons.people_outline_rounded,
              color: AppTheme.accentBlue,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _StatCard(
              label: 'Shoes in DB',
              count: _totalShoes.toString(),
              icon: Icons.inventory_2_outlined,
              color: AppTheme.success,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTiles() {
    return Column(
      children: [
        AnimatedFadeSlideIn(
          delay: const Duration(milliseconds: 300),
          child: _ManagementTile(
            title: 'User Management',
            subtitle: 'View and edit registered profiles',
            icon: Icons.manage_accounts_outlined,
            color: AppTheme.accentBlue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdminUsersScreen()),
              ).then((_) => _loadDashboardData());
            },
          ),
        ),
        const SizedBox(height: 16),
        AnimatedFadeSlideIn(
          delay: const Duration(milliseconds: 400),
          child: _ManagementTile(
            title: 'Shoe Catalog',
            subtitle: 'Add or update medical footwear',
            icon: Icons.category_outlined,
            color: AppTheme.success,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdminShoesScreen()),
              ).then((_) => _loadDashboardData());
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSystemStatus() {
    return AnimatedFadeSlideIn(
      delay: const Duration(milliseconds: 500),
      child: ModernCard(
        padding: const EdgeInsets.all(20),
        color: AppTheme.primaryTeal.withValues(alpha: 0.05),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: AppTheme.success, shape: BoxShape.circle),
              child: const Icon(Icons.check, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'System Operational',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary),
                  ),
                  Text(
                    'All medical diagnostics APIs are online.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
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

class _StatCard extends StatelessWidget {
  final String label;
  final String count;
  final IconData icon;
  final Color color;

  const _StatCard({required this.label, required this.count, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 16),
          Text(
            count,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ManagementTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ManagementTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: ModernCard(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppTheme.textPlaceholder),
          ],
        ),
      ),
    );
  }
}
