import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/url_launcher_helper.dart';
import '../../data/models/rule_model.dart';
import '../../data/repositories/panduan_repository.dart';

class ContactInfoCards extends StatelessWidget {
  final PanduanContactInfo? contactInfo;
  final List<EmergencyContactModel> emergencyContacts;

  const ContactInfoCards({
    super.key,
    this.contactInfo,
    this.emergencyContacts = const [],
  });

  @override
  Widget build(BuildContext context) {
    final info = contactInfo ??
        const PanduanContactInfo(
          hotlinePhone: '6285161191942',
          hotlineDisplay: '+62 851-6119-1942',
          instagramHandle: '@buper_bedengan',
          instagramUrl: 'https://instagram.com/buper_bedengan',
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildContactCard(
                  icon: Icons.phone_in_talk_rounded,
                  label: 'HOTLINE PENGELOLA',
                  value: info.hotlineDisplay,
                  onTap: () => UrlLauncherHelper.openWhatsApp(
                    context,
                    phone: info.hotlinePhone,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildContactCard(
                  icon: Icons.camera_alt_outlined,
                  label: 'INSTAGRAM',
                  value: info.instagramHandle,
                  onTap: () => UrlLauncherHelper.openUrl(
                    context,
                    info.instagramUrl,
                    errorMessage: 'Tidak dapat membuka Instagram.',
                  ),
                ),
              ),
            ],
          ),
          if (emergencyContacts.length > 1) ...[
            const SizedBox(height: 12),
            ...emergencyContacts.skip(1).map(
              (contact) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GestureDetector(
                  onTap: () => UrlLauncherHelper.makePhoneCall(
                    context,
                    phone: contact.phoneNumber,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.sageBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_phone_rounded,
                          size: 18,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                contact.title,
                                style: const TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.forest,
                                ),
                              ),
                              Text(
                                contact.locationDetail.isNotEmpty
                                    ? '${contact.phoneNumber} • ${contact.locationDetail}'
                                    : contact.phoneNumber,
                                style: const TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.call_made_rounded,
                          size: 16,
                          color: AppColors.forestMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.sageBorder,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 22,
              color: AppColors.forestMuted,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textLight,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.forest,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
