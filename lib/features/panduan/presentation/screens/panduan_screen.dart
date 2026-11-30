import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/app_routes.dart';
import '../../../../shared_widgets/floating_navbar.dart';
import '../../../home/presentation/widgets/home_header.dart';
import '../viewmodels/panduan_viewmodel.dart';
import '../widgets/contact_info_cards.dart';
import '../widgets/evacuation_map_card.dart';
import '../widgets/rule_item_card.dart';
import '../widgets/warning_card.dart';

class PanduanScreen extends StatefulWidget {
  const PanduanScreen({super.key});

  @override
  State<PanduanScreen> createState() => _PanduanScreenState();
}

class _PanduanScreenState extends State<PanduanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PanduanViewModel>().loadPanduan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Consumer<PanduanViewModel>(
            builder: (context, vm, _) {
              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => vm.loadPanduan(forceRefresh: true),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SafeArea(
                        bottom: false,
                        child: HomeHeader(
                          showBackButton: true,
                          onBackPressed: () => Navigator.maybePop(context),
                        ),
                      ),
                      _buildHeader(),
                      if (vm.isOfflineFallback && vm.hasLoaded) ...[
                        const SizedBox(height: 12),
                        _buildOfflineNotice(vm),
                      ],
                      const SizedBox(height: 20),
                      WarningCard(hotlinePhone: vm.contactInfo.hotlinePhone),
                      const SizedBox(height: 28),
                      _buildSectionTitle(),
                      const SizedBox(height: 12),
                      if (vm.isLoading && !vm.hasLoaded)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: vm.rules.length,
                          itemBuilder: (context, index) {
                            return RuleItemCard(rule: vm.rules[index]);
                          },
                        ),
                      const SizedBox(height: 24),
                      EvacuationMapCard(mapImageUrl: vm.evacuationMapUrl),
                      const SizedBox(height: 20),
                      ContactInfoCards(
                        contactInfo: vm.contactInfo,
                        emergencyContacts: vm.emergencyContacts,
                      ),
                      const SizedBox(height: 32),
                      _buildFooter(),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              );
            },
          ),
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: FloatingNavbar(
              currentIndex: -1,
              onItemSelected: (index) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.dashboard,
                  (route) => false,
                  arguments: index,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineNotice(PanduanViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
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
                'Menampilkan panduan cadangan offline. Tarik ke bawah untuk menyegarkan.',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 11.5,
                  color: Color(0xFF92400E),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => vm.loadPanduan(forceRefresh: true),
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
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.sageLight,
              borderRadius: BorderRadius.circular(100),
            ),
            child: const Text(
              'Informasi & Keselamatan Kawasan',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.forest,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Panduan & Tata Tertib\nPengunjung',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.forest,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Demi keamanan, kenyamanan bersama, dan kelestarian ekosistem alam bumi perkemahan Bedengan Malang.',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Tata Tertib Pengunjung',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.forest,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFDCEAD7),
              borderRadius: BorderRadius.circular(100),
            ),
            child: const Text(
              'Wajib Dipatuhi',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.forest,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return const Center(
      child: Column(
        children: [
          Text(
            'SALAM LESTARI',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.forest,
              letterSpacing: 1.0,
            ),
          ),
          SizedBox(height: 6),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              '"Lestari Alamku, Nyaman Berkemah di Bedengan Xplore."',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 12,
                fontWeight: FontWeight.w400,
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
