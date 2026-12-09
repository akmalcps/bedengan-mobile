import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_header_tokens.dart';
import '../../../../core/widgets/app_header.dart';
import '../viewmodels/katalog_viewmodel.dart';
import '../widgets/katalog_header.dart';
import '../widgets/photographer_item_card.dart';
import '../widgets/register_vendor_card.dart';
import '../widgets/rental_item_card.dart';
import '../widgets/warung_item_card.dart';

class KatalogScreen extends StatefulWidget {
  const KatalogScreen({super.key});

  @override
  State<KatalogScreen> createState() => _KatalogScreenState();
}

class _KatalogScreenState extends State<KatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<KatalogViewModel>();
      if (_searchController.text != vm.searchQuery) {
        _searchController.text = vm.searchQuery;
      }
      vm.loadCatalogs();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Consumer<KatalogViewModel>(
          builder: (context, vm, _) {
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => vm.loadCatalogs(forceRefresh: true),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppHeader(
                      showBackButton: true,
                      onBackPressed: () => Navigator.maybePop(context),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: AppHeaderTokens.bodyTopSpacing(
                              MediaQuery.sizeOf(context).width,
                            ),
                          ),
                          KatalogHeader(
                            selectedFilterIndex: vm.selectedFilterIndex,
                            onFilterChanged: vm.setFilterIndex,
                            searchController: _searchController,
                            onSearchChanged: vm.setSearchQuery,
                            showBackButton: true,
                            onBackPressed: () => Navigator.maybePop(context),
                          ),
                          const SizedBox(height: 24),
                          _buildCatalogBody(vm),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCatalogBody(KatalogViewModel vm) {
    if (vm.isLoading && !vm.hasLoaded) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 64.0),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (vm.errorMessage != null && !vm.hasLoaded) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color: AppColors.textLight.withValues(alpha: 0.8),
              ),
              const SizedBox(height: 12),
              const Text(
                'Gagal memuat data katalog',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.forest,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                vm.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => vm.loadCatalogs(forceRefresh: true),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.forest,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const RegisterVendorCard(),
              const SizedBox(height: 120),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (vm.showWarung) ...[
          _buildSectionTitle(
            title: 'Warung & Kuliner Lokal',
            subtitle: 'Warung warga lokal di sekitar area camping',
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: vm.filteredWarungs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              return WarungItemCard(warung: vm.filteredWarungs[index]);
            },
          ),
          const SizedBox(height: 28),
        ],
        if (vm.showRental) ...[
          _buildSectionTitle(
            title: 'Sewa Alat Camping & Outdoor',
            subtitle: 'Rental peralatan camping resmi di Bedengan',
            prefixIcon: Icons.change_history_rounded,
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: vm.filteredRentals.length,
            separatorBuilder: (context, index) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              return RentalItemCard(rental: vm.filteredRentals[index]);
            },
          ),
          const SizedBox(height: 28),
        ],
        if (vm.showPhotographer) ...[
          _buildSectionTitle(
            title: 'Fotografer Wedding & Prewedding',
            subtitle:
                'Nature, love, and timeless memories\nAbadikan momen spesialmu dengan keindahan alam Bedengan sebagai saksinya',
            prefixIcon: Icons.camera_alt_outlined,
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: vm.filteredPhotographers.length,
            separatorBuilder: (context, index) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              return PhotographerItemCard(
                photographer: vm.filteredPhotographers[index],
              );
            },
          ),
          const SizedBox(height: 24),
        ],
        if (!vm.hasVisibleResults) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40.0),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 48,
                    color: AppColors.textLight.withValues(alpha: 0.8),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tidak ada hasil ditemukan',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Coba kata kunci pencarian atau filter lain',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        const RegisterVendorCard(),
        const SizedBox(height: 120),
      ],
    );
  }

  Widget _buildSectionTitle({
    required String title,
    required String subtitle,
    IconData? prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (prefixIcon != null) ...[
              Icon(prefixIcon, size: 20, color: AppColors.primaryDark),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.forest,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 13,
            fontWeight: FontWeight.w400,
            height: 1.4,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
