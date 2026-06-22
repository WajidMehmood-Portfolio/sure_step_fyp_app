import 'package:flutter/material.dart';
import 'route_constants.dart';

class NavigationService {
  /// Navigate from any screen to another, passing user data consistently
  static void navigateTo(
    BuildContext context,
    String routeName, {
    Map<String, dynamic>? userData,
    bool replace = false,
  }) {
    final args = userData ?? {};

    if (replace) {
      Navigator.pushReplacementNamed(context, routeName, arguments: args);
    } else {
      Navigator.pushNamed(context, routeName, arguments: args);
    }
  }

  /// Navigate and replace current route
  static void pushReplacementTo(
    BuildContext context,
    String routeName, {
    Map<String, dynamic>? userData,
  }) {
    Navigator.pushReplacementNamed(
      context,
      routeName,
      arguments: userData ?? {},
    );
  }

  /// Navigate and clear the entire back stack
  static void pushAndClearStackTo(
    BuildContext context,
    String routeName, {
    Map<String, dynamic>? userData,
  }) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      routeName,
      (route) => false,
      arguments: userData ?? {},
    );
  }

  /// Go back to dashboard with user data
  static void goToDashboard(
    BuildContext context, {
    required String username,
    required String userEmail,
    int? userId,
    String? token,
  }) {
    Navigator.pushReplacementNamed(
      context,
      RouteConstants.dashboard,
      arguments: {
        'username': username,
        'userEmail': userEmail,
        'userId': userId,
        'token': token,
      },
    );
  }

  /// Logout and go to login
  static void logout(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      RouteConstants.login,
      (route) => false,
    );
  }

  /// Close drawer first, then navigate
  static void navigateFromDrawer(
    BuildContext context,
    String routeName, {
    Map<String, dynamic>? userData,
  }) {
    Navigator.pop(context); // Close drawer
    Navigator.pushNamed(context, routeName, arguments: userData);
  }
}