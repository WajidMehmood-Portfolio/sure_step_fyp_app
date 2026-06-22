import 'package:flutter/material.dart';
import '../helpers/route_constants.dart';
import '../helpers/app_theme.dart';

class AppDrawer extends StatelessWidget {
  final String username;
  final String userEmail;
  final int? userId;
  final String? token;
  final String currentRoute;
  final VoidCallback onLogout;

  const AppDrawer({
    super.key,
    required this.username,
    required this.userEmail,
    this.userId,
    this.token,
    required this.currentRoute,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 300,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      backgroundColor: AppTheme.surface,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),

            // Menu Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
                children: [
                  _buildMenuItem(
                    context,
                    icon: Icons.dashboard_outlined,
                    activeIcon: Icons.dashboard_rounded,
                    title: 'Dashboard',
                    route: RouteConstants.dashboard,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.health_and_safety_outlined,
                    activeIcon: Icons.health_and_safety_rounded,
                    title: 'Ulcer Detection',
                    route: RouteConstants.ulcer,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.straighten_rounded,
                    activeIcon: Icons.straighten_rounded,
                    title: 'Foot Measurement',
                    route: RouteConstants.measurement,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.shopping_bag_outlined,
                    activeIcon: Icons.shopping_bag_rounded,
                    title: 'Shoe Recommendations',
                    route: RouteConstants.shoeList,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.favorite_outline,
                    activeIcon: Icons.favorite_rounded,
                    title: 'Care Guidance',
                    route: RouteConstants.careGuidance,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.play_circle_outline,
                    activeIcon: Icons.play_circle_fill_rounded,
                    title: 'Demo Video',
                    route: RouteConstants.demo,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.info_outline,
                    activeIcon: Icons.info_rounded,
                    title: 'About Us',
                    route: RouteConstants.about,
                  ),
                ],
              ),
            ),

            // Footer / Logout
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primaryTeal.withValues(alpha: 0.05),
        border: const Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.primaryGradient,
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  username,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  userEmail,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required IconData activeIcon,
    required String title,
    required String route,
  }) {
    final isActive = currentRoute == route;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        onTap: () {
          Navigator.pop(context); // Close drawer
          if (!isActive) {
            Navigator.pushNamed(
              context,
              route,
              arguments: {
                'username': username,
                'userEmail': userEmail,
                'userId': userId,
                'token': token,
              },
            );
          }
        },
        leading: Icon(
          isActive ? activeIcon : icon,
          color: isActive ? AppTheme.primaryTeal : AppTheme.textSecondary,
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? AppTheme.primaryTeal : AppTheme.textPrimary,
          ),
        ),
        trailing: isActive
            ? Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.primaryTeal,
                  borderRadius: BorderRadius.circular(2),
                ),
              )
            : const Icon(Icons.chevron_right, size: 18, color: AppTheme.textPlaceholder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: isActive ? AppTheme.primaryTeal.withValues(alpha: 0.05) : null,
        dense: true,
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Divider(height: 1),
          const SizedBox(height: 16),
          ListTile(
            onTap: onLogout,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.logout_rounded, color: AppTheme.error, size: 20),
            ),
            title: const Text(
              'Logout',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.error,
              ),
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ],
      ),
    );
  }
}
