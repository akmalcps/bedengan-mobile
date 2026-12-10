import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_header_tokens.dart';
import '../../../../core/theme/app_navbar_tokens.dart';
import '../viewmodels/ground_viewmodel.dart';
import '../widgets/etiquette_card.dart';
import '../widgets/ground_item_card.dart';
import '../widgets/overall_map_card.dart';

class GroundCampingScreen extends StatefulWidget {
  const GroundCampingScreen({super.key});

  @override
  State<GroundCampingScreen> createState() => _GroundCampingScreenState();
}

class _GroundCampingScreenState extends State<GroundCampingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GroundViewModel>().loadGrounds();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: Consumer<GroundViewModel>(
        builder: (context, vm, _) {
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => vm.loadGrounds(forceRefresh: true),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: AppHeaderTokens.bodyTopSpacing(
                        MediaQuery.sizeOf(context).width,
                      ),
                    ),
                    _buildHeaderSection(),
                    const SizedBox(height: 20),
                    const OverallMapCard(),
                    const SizedBox(height: 24),
                    const Text(
                      'Daftar Ground (A – M)',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.forest,
                      ),
                    ),
                    if (vm.isOfflineFallback) ...[
                      const SizedBox(height: 10),
                      _buildOfflineNotice(vm),
                    ],
                    const SizedBox(height: 14),
                    _buildGroundList(vm),
                    const SizedBox(height: 20),
                    const EtiquetteCard(),
                    SizedBox(
                      height: AppNavbarTokens.contentBottomPadding(context),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOfflineNotice(GroundViewModel vm) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF5E6B8)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 16,
            color: Color(0xFFB45309),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Mode cadangan offline aktif. Tarik ke bawah untuk menyinkronkan ulang.',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 11.5,
                color: Color(0xFF92400E),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => vm.loadGrounds(forceRefresh: true),
            child: const Text(
              'Coba Lagi',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.forest,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroundList(GroundViewModel vm) {
    if (vm.isLoading && vm.grounds.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    final grounds = vm.grounds;
    if (grounds.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32.0),
        child: Center(
          child: Text(
            'Zona ground tidak ditemukan.',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: grounds.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return GroundItemCard(ground: grounds[index]);
      },
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.sageLight.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: AppColors.sageBorder, width: 0.8),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_on_rounded,
                size: 14,
                color: AppColors.primaryDark,
              ),
              SizedBox(width: 5),
              Text(
                '13 Zona Berkemah Terpadu',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.forest,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Ground Camping\nBedengan',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 27,
            fontWeight: FontWeight.w800,
            color: AppColors.forest,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
            children: [
              TextSpan(text: 'Pilih zona berkemah ideal Anda dari '),
              TextSpan(
                text: 'Ground A hingga Ground M',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.forest,
                ),
              ),
              TextSpan(
                text: '. Temukan area tepi sungai jernih, keteduhan pinus lebat, hingga akses dekat pos utama.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
