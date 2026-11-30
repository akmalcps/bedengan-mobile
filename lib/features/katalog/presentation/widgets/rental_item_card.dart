import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/url_launcher_helper.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../data/models/katalog_models.dart';

class RentalItemCard extends StatelessWidget {
  final RentalModel rental;

  const RentalItemCard({
    super.key,
    required this.rental,
  });

  Widget _buildEquipmentItem(RentalEquipmentItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.sageBorder.withValues(alpha: 0.8),
          width: 0.8,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AppNetworkImage(
            imageUrl: item.imageUrl,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(8),
            fallbackIcon: Icons.cabin_rounded,
            fallbackIconSize: 20,
            loadingIndicatorSize: 16,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.forest,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rental.name,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.forest,
            ),
          ),
          const SizedBox(height: 10),
          AppNetworkImage(
            imageUrl: rental.bannerUrl,
            width: double.infinity,
            height: 150,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(14),
            fallbackAsset: AppAssets.mapPreview,
            fallbackIcon: Icons.cabin_rounded,
            fallbackIconSize: 44,
            loadingIndicatorSize: 24,
          ),
          const SizedBox(height: 12),
          Text(
            rental.description,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Pilihan Perlengkapan Camping:',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.forest,
            ),
          ),
          const SizedBox(height: 10),
          Column(
            children: rental.items.map(_buildEquipmentItem).toList(),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => UrlLauncherHelper.openUrl(
              context,
              rental.waLink,
              errorMessage: 'Tidak dapat membuka WhatsApp.',
            ),
            behavior: HitTestBehavior.opaque,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Hubungi WA',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.forest,
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.forest,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
