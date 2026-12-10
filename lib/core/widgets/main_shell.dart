import 'package:flutter/material.dart';

import '../../features/ai_assistant/presentation/widgets/floating_ai_dialog.dart';
import '../../features/ground_camping/presentation/screens/ground_camping_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/katalog/presentation/screens/katalog_screen.dart';
import '../../features/panduan/presentation/screens/panduan_screen.dart';
import '../constants/app_colors.dart';
import '../theme/app_navbar_tokens.dart';
import '../theme/custom_page_transitions.dart';
import '../utils/app_routes.dart';
import 'app_floating_navbar.dart';
import 'app_header.dart';

class MainShell extends StatefulWidget {
  final NavTab initialTab;

  const MainShell({
    super.key,
    this.initialTab = NavTab.home,
  });

  static NavTab deriveTabFromRoute(String? routeName) {
    if (routeName == AppRoutes.katalog) {
      return NavTab.katalog;
    }
    return NavTab.home;
  }

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<NavigatorState> _nestedNavigatorKey =
      GlobalKey<NavigatorState>();
  late final _ShellNavigatorObserver _routeObserver;
  late String _activeRouteName;
  bool _canPopNested = false;

  @override
  void initState() {
    super.initState();
    _activeRouteName = widget.initialTab == NavTab.katalog
        ? AppRoutes.katalog
        : AppRoutes.home;
    _routeObserver = _ShellNavigatorObserver(onRouteChanged: _syncRouteState);
  }

  void _syncRouteState(String? routeName) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final canPop = _nestedNavigatorKey.currentState?.canPop() ?? false;
      final nextRoute = routeName ?? _activeRouteName;
      if (nextRoute == _activeRouteName && canPop == _canPopNested) return;
      setState(() {
        _activeRouteName = nextRoute;
        _canPopNested = canPop;
      });
    });
  }

  void _handleTabSelected(NavTab targetTab) {
    final nav = _nestedNavigatorKey.currentState;
    if (nav == null) return;

    final targetRoute =
        targetTab == NavTab.katalog ? AppRoutes.katalog : AppRoutes.home;

    if (_canPopNested) {
      nav.popUntil((route) => route.isFirst);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_activeRouteName != targetRoute) {
          nav.pushReplacementNamed(targetRoute);
        }
      });
      return;
    }

    if (_activeRouteName != targetRoute) {
      nav.pushReplacementNamed(targetRoute);
    }
  }

  void _openAIDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      barrierLabel: 'Dismiss Tanya AI',
      barrierColor: Colors.black.withValues(alpha: 0.4),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, anim1, anim2) => const FloatingAIDialog(),
      transitionBuilder: (context, anim1, anim2, child) {
        final curve = CurvedAnimation(parent: anim1, curve: Curves.easeOutBack);
        return ScaleTransition(
          scale: curve,
          child: FadeTransition(
            opacity: anim1,
            child: child,
          ),
        );
      },
    );
  }

  Route<dynamic> _onGenerateShellRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.katalog:
        return AppContentPageRoute(
          settings: settings,
          builder: (_) => const KatalogScreen(),
        );
      case AppRoutes.groundCamping:
        return AppContentPageRoute(
          settings: settings,
          builder: (_) => const GroundCampingScreen(),
        );
      case AppRoutes.panduan:
        return AppContentPageRoute(
          settings: settings,
          builder: (_) => const PanduanScreen(),
        );
      case AppRoutes.home:
      default:
        return AppContentPageRoute(
          settings: RouteSettings(
            name: settings.name ?? AppRoutes.home,
            arguments: settings.arguments,
          ),
          builder: (_) => const HomeScreen(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeTab = MainShell.deriveTabFromRoute(_activeRouteName);

    return PopScope(
      canPop: !_canPopNested,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _nestedNavigatorKey.currentState?.maybePop();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            AppHeader(
              showBackButton: _canPopNested,
              onBackPressed: () => _nestedNavigatorKey.currentState?.maybePop(),
            ),
            Expanded(
              child: Stack(
                children: [
                  Navigator(
                    key: _nestedNavigatorKey,
                    observers: [_routeObserver],
                    initialRoute: widget.initialTab == NavTab.katalog
                        ? AppRoutes.katalog
                        : AppRoutes.home,
                    onGenerateRoute: _onGenerateShellRoute,
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: AppNavbarTokens.bottomMargin(context),
                    child: AppFloatingNavbar(
                      activeTab: activeTab,
                      onTabSelected: _handleTabSelected,
                      onAiTap: () => _openAIDialog(context),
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
}

class _ShellNavigatorObserver extends NavigatorObserver {
  final ValueChanged<String?> onRouteChanged;

  _ShellNavigatorObserver({required this.onRouteChanged});

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    onRouteChanged(route.settings.name);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    onRouteChanged(previousRoute?.settings.name);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    onRouteChanged(newRoute?.settings.name);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    onRouteChanged(previousRoute?.settings.name);
  }
}
