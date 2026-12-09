import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_assets.dart';
import '../theme/app_header_tokens.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final String? title;
  final Widget? rightAction;

  const AppHeader({
    super.key,
    this.showBackButton = false,
    this.onBackPressed,
    this.title,
    this.rightAction,
  });

  @override
  Size get preferredSize => const Size.fromHeight(
        AppHeaderTokens.minContentHeight +
            (AppHeaderTokens.verticalPadding * 2) +
            AppHeaderTokens.borderThickness,
      );

  @override
  Widget build(BuildContext context) {
    final canPop = showBackButton || Navigator.canPop(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = AppHeaderTokens.horizontalPadding(screenWidth);
    final hasTitle = title != null && title!.trim().isNotEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Container(
        decoration: const BoxDecoration(
          color: AppHeaderTokens.backgroundColor,
          border: Border(
            bottom: BorderSide(
              color: AppHeaderTokens.borderColor,
              width: AppHeaderTokens.borderThickness,
            ),
          ),
        ),
        child: SafeArea(
          left: true,
          right: true,
          top: true,
          bottom: false,
          child: MediaQuery.withClampedTextScaling(
            minScaleFactor: AppHeaderTokens.minTextScaleFactor,
            maxScaleFactor: AppHeaderTokens.maxTextScaleFactor,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: AppHeaderTokens.verticalPadding,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppHeaderTokens.minContentHeight,
                ),
                child: Row(
                  children: [
                    if (canPop)
                      SizedBox(
                        width: AppHeaderTokens.slotSize,
                        height: AppHeaderTokens.slotSize,
                        child: IconButton(
                          onPressed:
                              onBackPressed ?? () => Navigator.maybePop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: AppHeaderTokens.slotSize,
                            minHeight: AppHeaderTokens.slotSize,
                          ),
                          icon: const Icon(
                            Icons.chevron_left_rounded,
                            size: AppHeaderTokens.backIconSize,
                            color: AppHeaderTokens.backIconColor,
                          ),
                        ),
                      )
                    else
                      const SizedBox(
                        width: AppHeaderTokens.slotSize,
                        height: AppHeaderTokens.slotSize,
                      ),
                    Expanded(
                      child: Center(
                        child: hasTitle ? _buildTitle() : _buildBrandLockup(),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: AppHeaderTokens.slotSize,
                        minHeight: AppHeaderTokens.slotSize,
                      ),
                      child: rightAction ??
                          const SizedBox(
                            width: AppHeaderTokens.slotSize,
                            height: AppHeaderTokens.slotSize,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandLockup() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            AppAssets.appLogo,
            height: AppHeaderTokens.brandLogoHeight,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.terrain,
              size: AppHeaderTokens.brandLogoHeight,
              color: AppHeaderTokens.brandAccentColor,
            ),
          ),
          const SizedBox(width: AppHeaderTokens.brandLogoGap),
          const Text(
            'BEDENGAN ',
            style: TextStyle(
              fontSize: AppHeaderTokens.brandTextSize,
              fontWeight: AppHeaderTokens.brandTextWeight,
              letterSpacing: AppHeaderTokens.brandLetterSpacing,
              color: AppHeaderTokens.brandPrimaryColor,
            ),
          ),
          const Text(
            'XPLORE',
            style: TextStyle(
              fontSize: AppHeaderTokens.brandTextSize,
              fontWeight: AppHeaderTokens.brandTextWeight,
              letterSpacing: AppHeaderTokens.brandLetterSpacing,
              color: AppHeaderTokens.brandAccentColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      title!.trim(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: AppHeaderTokens.titleTextSize,
        fontWeight: AppHeaderTokens.titleTextWeight,
        letterSpacing: AppHeaderTokens.titleLetterSpacing,
        color: AppHeaderTokens.titleColor,
      ),
    );
  }
}

