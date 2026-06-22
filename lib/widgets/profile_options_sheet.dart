import 'package:flutter/material.dart';
import '../helpers/app_theme.dart';
import '../helpers/route_constants.dart';

class ProfileOptionsSheet extends StatelessWidget {
  final String username;
  final String userEmail;
  final VoidCallback onLogout;

  const ProfileOptionsSheet({
    super.key,
    required this.username,
    required this.userEmail,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          _buildUserInfo(),
          const SizedBox(height: 24),
          const Divider(height: 1),
          _buildMenuOption(
            icon: Icons.person_outline,
            title: 'Edit Profile',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, RouteConstants.profile);
            },
          ),
          _buildMenuOption(
            icon: Icons.lock_outline,
            title: 'Change Password',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, RouteConstants.forgotPassword);
            },
          ),
          _buildMenuOption(
            icon: Icons.history_rounded,
            title: 'Health History',
            onTap: () {
              Navigator.pop(context);
            },
          ),
          _buildMenuOption(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            onTap: () {
              Navigator.pop(context);
            },
          ),
          const Divider(height: 1),
          _buildMenuOption(
            icon: Icons.logout_rounded,
            title: 'Logout',
            textColor: AppTheme.error,
            iconColor: AppTheme.error,
            onTap: () {
              Navigator.pop(context);
              onLogout();
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildUserInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.primaryGradient,
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  username,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  userEmail,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor ?? AppTheme.textPrimary, size: 22),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textColor ?? AppTheme.textPrimary,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20, color: AppTheme.textPlaceholder),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
    );
  }
}
