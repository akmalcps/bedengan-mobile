import 'package:flutter/material.dart';

import '../../features/katalog/presentation/screens/register_vendor_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../theme/custom_page_transitions.dart';
import '../widgets/app_floating_navbar.dart';
import '../widgets/main_shell.dart';

class AppRoutes {
  static const String splash = '/';
  static const String dashboard = '/dashboard';
  static const String home = '/home';
  static const String groundCamping = '/ground-camping';
  static const String panduan = '/panduan';
  static const String katalog = '/katalog';
  static const String registerVendor = '/register-vendor';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return AppContentPageRoute(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case dashboard:
        final initialIndex = settings.arguments as int? ?? 0;
        return AppContentPageRoute(
          settings: settings,
          builder: (_) => MainShell(
            initialTab: initialIndex == 1 ? NavTab.katalog : NavTab.home,
          ),
        );
      case home:
        return AppContentPageRoute(
          settings: settings,
          builder: (_) => const MainShell(initialTab: NavTab.home),
        );
      case katalog:
        return AppContentPageRoute(
          settings: settings,
          builder: (_) => const MainShell(initialTab: NavTab.katalog),
        );
      case registerVendor:
        return AppContentPageRoute(
          settings: settings,
          builder: (_) => const RegisterVendorScreen(),
        );
      default:
        return AppContentPageRoute(
          settings: settings,
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
