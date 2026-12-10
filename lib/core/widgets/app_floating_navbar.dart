import 'package:flutter/material.dart';

import '../theme/app_navbar_tokens.dart';

enum NavTab { home, katalog }

class AppFloatingNavbar extends StatelessWidget {
  final NavTab activeTab;
  final ValueChanged<NavTab> onTabSelected;
  final VoidCallback onAiTap;

  const AppFloatingNavbar({
    super.key,
    required this.activeTab,
    required this.onTabSelected,
    required this.onAiTap,
  });

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      minScaleFactor: AppNavbarTokens.minTextScaleFactor,
      maxScaleFactor: AppNavbarTokens.maxTextScaleFactor,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppNavbarTokens.horizontalMargin,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppNavbarTokens.maxWidth,
            ),
            child: Container(
              height: AppNavbarTokens.capsuleHeight,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: AppNavbarTokens.backgroundColor,
                borderRadius: BorderRadius.circular(AppNavbarTokens.outerRadius),
                border: Border.all(
                  color: AppNavbarTokens.borderColor,
                  width: AppNavbarTokens.borderThickness,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    spreadRadius: 1,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _NavItemButton(
                      label: 'Home',
                      icon: Icons.home_rounded,
                      isSelected: activeTab == NavTab.home,
                      onTap: () => onTabSelected(NavTab.home),
                    ),
                  ),
                  Expanded(
                    child: _NavItemButton(
                      label: 'Katalog',
                      icon: Icons.menu_book_rounded,
                      isSelected: activeTab == NavTab.katalog,
                      onTap: () => onTabSelected(NavTab.katalog),
                    ),
                  ),
                  Expanded(
                    child: _NavItemButton(
                      label: 'Tanya AI',
                      icon: Icons.auto_awesome,
                      isSelected: false,
                      onTap: onAiTap,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItemButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final itemColor = isSelected
        ? AppNavbarTokens.activeColor
        : AppNavbarTokens.inactiveColor;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppNavbarTokens.minTapTarget,
          minHeight: AppNavbarTokens.minTapTarget,
        ),
        child: Center(
          child: AnimatedContainer(
            duration: AppNavbarTokens.pillAnimationDuration,
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppNavbarTokens.activePillColor
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 20, color: itemColor),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: itemColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
