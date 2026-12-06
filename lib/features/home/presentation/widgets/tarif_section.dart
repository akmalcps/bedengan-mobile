import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class TarifSection extends StatelessWidget {
  const TarifSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          const Text(
            'TARIF',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Rincian Harga Tiket & Parkir',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.forest,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tarif masuk kawasan Bumi Perkemahan Bedengan Malang',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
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
                _buildCategoryBadge(
                  label: 'Wisata (Non-Camping)',
                  backgroundColor: const Color(0xFFFFF8E6),
                  borderColor: const Color(0xFFF3E1B0),
                  textColor: const Color(0xFF8A4B08),
                ),
                const SizedBox(height: 10),
                _buildPriceSubCard(
                  ticketItems: const [
                    _TarifRowItem(label: 'Tiket Masuk Dewasa', price: 'Rp10.000'),
                    _TarifRowItem(label: 'Tiket Masuk Anak-anak', price: 'Rp5.000'),
                  ],
                  parkingItems: const [
                    _TarifRowItem(label: 'Parkir Sepeda Motor', price: 'Rp3.000'),
                    _TarifRowItem(label: 'Parkir Mobil', price: 'Rp10.000'),
                  ],
                  bulletColor: const Color(0xFF8A4B08),
                ),
                const SizedBox(height: 18),
                _buildCategoryBadge(
                  label: 'Camping (Menginap)',
                  backgroundColor: const Color(0xFFE8F8F0),
                  borderColor: const Color(0xFFBCEAD5),
                  textColor: const Color(0xFF0F6B46),
                ),
                const SizedBox(height: 10),
                _buildPriceSubCard(
                  ticketItems: const [
                    _TarifRowItem(label: 'Tiket Camping Dewasa', price: 'Rp20.000'),
                    _TarifRowItem(label: 'Tiket Camping Anak-anak', price: 'Rp10.000'),
                  ],
                  parkingItems: const [
                    _TarifRowItem(label: 'Parkir Inap Motor', price: 'Rp5.000'),
                    _TarifRowItem(label: 'Parkir Inap Mobil', price: 'Rp15.000'),
                  ],
                  bulletColor: const Color(0xFF0F6B46),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF8F3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.info,
                          size: 18,
                          color: Color(0xFF0F6B46),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Pembayaran dilakukan langsung secara tunai/QRIS di loket pos masuk Bedengan.',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            height: 1.45,
                            color: Color(0xFF0F6B46),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBadge({
    required String label,
    required Color backgroundColor,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildPriceSubCard({
    required List<_TarifRowItem> ticketItems,
    required List<_TarifRowItem> parkingItems,
    required Color bulletColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFECECEC), width: 1),
      ),
      child: Column(
        children: [
          for (int i = 0; i < ticketItems.length; i++) ...[
            _buildPriceRow(
              item: ticketItems[i],
              bulletColor: bulletColor,
              showBullet: true,
              priceWeight: FontWeight.w700,
            ),
            if (i < ticketItems.length - 1) const SizedBox(height: 10),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(
              height: 1,
              thickness: 1,
              color: Color(0xFFEAEAEA),
            ),
          ),
          for (int i = 0; i < parkingItems.length; i++) ...[
            _buildPriceRow(
              item: parkingItems[i],
              bulletColor: bulletColor,
              showBullet: false,
              priceWeight: FontWeight.w600,
            ),
            if (i < parkingItems.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildPriceRow({
    required _TarifRowItem item,
    required Color bulletColor,
    required bool showBullet,
    required FontWeight priceWeight,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showBullet) ...[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: bulletColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            item.label,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.forest,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          item.price,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 13,
            fontWeight: priceWeight,
            color: AppColors.forest,
          ),
        ),
      ],
    );
  }
}

class _TarifRowItem {
  final String label;
  final String price;

  const _TarifRowItem({
    required this.label,
    required this.price,
  });
}
