import 'package:flutter/material.dart';

import '../constants/api_config.dart';
import '../constants/app_colors.dart';

class AppNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? fallbackAsset;
  final IconData fallbackIcon;
  final double fallbackIconSize;
  final Color placeholderColor;
  final double loadingIndicatorSize;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackAsset,
    this.fallbackIcon = Icons.image_not_supported_outlined,
    this.fallbackIconSize = 28,
    this.placeholderColor = const Color(0xFFE2EBE2),
    this.loadingIndicatorSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = ApiConfig.resolveImageUrl(imageUrl);
    final uri = Uri.tryParse(resolvedUrl);
    final hasValidUrl = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;

    Widget content;
    if (!hasValidUrl) {
      content = _buildFallback();
    } else {
      content = Image.network(
        resolvedUrl,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          final expected = progress.expectedTotalBytes;
          final loaded = progress.cumulativeBytesLoaded;
          final double? progressVal = (expected != null && expected > 0)
              ? loaded / expected
              : null;
          return Container(
            width: width,
            height: height,
            color: placeholderColor,
            child: Center(
              child: SizedBox(
                width: loadingIndicatorSize,
                height: loadingIndicatorSize,
                child: CircularProgressIndicator(
                  value: progressVal,
                  color: AppColors.primary,
                  strokeWidth: loadingIndicatorSize <= 18 ? 1.5 : 2.0,
                ),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _buildFallback(),
      );
    }

    final sized = SizedBox(width: width, height: height, child: content);
    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: sized);
    }
    return sized;
  }

  Widget _buildFallback() {
    if (fallbackAsset != null && fallbackAsset!.isNotEmpty) {
      return Image.asset(
        fallbackAsset!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildIconFallback(),
      );
    }
    return _buildIconFallback();
  }

  Widget _buildIconFallback() {
    return Container(
      width: width,
      height: height,
      color: AppColors.sageLight,
      child: Center(
        child: Icon(
          fallbackIcon,
          size: fallbackIconSize,
          color: AppColors.forestMuted,
        ),
      ),
    );
  }
}
