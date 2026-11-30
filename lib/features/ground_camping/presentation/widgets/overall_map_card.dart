import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../home/presentation/viewmodels/home_viewmodel.dart';

class OverallMapCard extends StatelessWidget {
  final String? mapImageUrl;

  const OverallMapCard({super.key, this.mapImageUrl});

  @override
  Widget build(BuildContext context) {
    final resolvedMapUrl =
        mapImageUrl ?? context.watch<HomeViewModel>().overallMapUrl;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.sageBorder.withValues(alpha: 0.7),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.map_outlined,
                  color: AppColors.forest,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Keseluruhan Tata Letak Ground',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.forest,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Sentuh peta untuk melihat tata letak zona',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppNetworkImage(
            imageUrl: resolvedMapUrl,
            width: double.infinity,
            height: 180,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(14),
            fallbackAsset: AppAssets.mapPreview,
            fallbackIcon: Icons.map_rounded,
            fallbackIconSize: 44,
          ),
        ],
      ),
    );
  }
}
