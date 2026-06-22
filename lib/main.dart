import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'helpers/route_constants.dart';
import 'helpers/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/personal_info_screen.dart';
import 'screens/weight_info_screen.dart';
import 'screens/foot_size_screen.dart';
import 'screens/activity_info_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/ulcer_detection_screen.dart';
import 'screens/measurement_screen.dart';
import 'screens/demo_screen.dart';
import 'screens/about_us_screen.dart';
import 'screens/care_guidance_screen.dart';
import 'screens/shoes/shoe_list_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/admin/admin_login_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode, // ✅ Enable only in debug mode
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sure Step',
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      theme: AppTheme.lightTheme,
      initialRoute: RouteConstants.splash,
      // Static routes (without arguments)
      routes: {
        RouteConstants.splash: (context) => const SplashScreen(),
        RouteConstants.login: (context) => const LoginScreen(),
        RouteConstants.signup: (context) => const SignupScreen(),
        RouteConstants.forgotPassword: (context) => const ForgotPasswordScreen(),
        RouteConstants.adminLogin: (context) => const AdminLoginScreen(),
        RouteConstants.adminDashboard: (context) => const AdminDashboardScreen(),
        RouteConstants.demo: (context) => const DemoScreen(),
        RouteConstants.about: (context) => const AboutUsScreen(),
        RouteConstants.profile: (context) => const EditProfileScreen(),
      },
      // Dynamic routes (with arguments)
      onGenerateRoute: (settings) {
        final args = settings.arguments as Map<String, dynamic>?;

        switch (settings.name) {
          case RouteConstants.dashboard:
            return MaterialPageRoute(
              builder: (context) => DashboardScreen(
                userEmail: args?['userEmail'],
                username: args?['username'],
                userId: args?['userId'],
                token: args?['token'],
              ),
            );

          case RouteConstants.ulcer:
            return MaterialPageRoute(
              builder: (context) => UlcerDetectionScreen(
                username: args?['username'] ?? 'User',
                userEmail: args?['userEmail'] ?? '',
                userId: args?['userId'],
                token: args?['token'],
              ),
            );

          case RouteConstants.measurement:
            return MaterialPageRoute(
              builder: (context) => MeasurementScreen(
                username: args?['username'] ?? 'User',
                userEmail: args?['userEmail'] ?? '',
                token: args?['token'] ?? '',
                userId: args?['userId'],
              ),
            );

          case RouteConstants.shoeList:
            return MaterialPageRoute(
              builder: (context) => ShoeListScreen(
                username: args?['username'],
                userEmail: args?['userEmail'],
                userId: args?['userId'],
                token: args?['token'],
              ),
            );

          case RouteConstants.careGuidance:
            return MaterialPageRoute(
              builder: (context) => CareGuidanceScreen(
                username: args?['username'] ?? 'User',
                userEmail: args?['userEmail'] ?? '',
                userId: args?['userId'],
                token: args?['token'],
              ),
            );

          case RouteConstants.personalInfo:
            return MaterialPageRoute(
              builder: (context) => PersonalInfoScreen(
                username: args?['username'] ?? 'User',
                userEmail: args?['userEmail'] ?? '',
                userId: args?['userId'],
              ),
            );

          case RouteConstants.weightInfo:
            return MaterialPageRoute(
              builder: (context) => WeightInfoScreen(
                username: args?['username'] ?? 'User',
                userEmail: args?['userEmail'] ?? '',
                userId: args?['userId'],
                ageRange: args?['ageRange'],
              ),
            );

          case RouteConstants.footSize:
            return MaterialPageRoute(
              builder: (context) => FootSizeScreen(
                username: args?['username'] ?? 'User',
                userEmail: args?['userEmail'] ?? '',
                userId: args?['userId'],
                ageRange: args?['ageRange'],
                weightRange: args?['weightRange'],
              ),
            );

          case RouteConstants.activityInfo:
            return MaterialPageRoute(
              builder: (context) => ActivityInfoScreen(
                username: args?['username'] ?? 'User',
                userEmail: args?['userEmail'] ?? '',
                userId: args?['userId'],
                ageRange: args?['ageRange'],
                weightRange: args?['weightRange'],
                footSize: args?['footSize'],
              ),
            );

          default:
            return MaterialPageRoute(
              builder: (context) => const LoginScreen(),
            );
        }
      },
    );
  }
}
