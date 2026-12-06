import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/about_bedengan_card.dart';
import '../widgets/home_header.dart';
import '../widgets/home_hero_buttons.dart';
import '../widgets/home_image_carousel.dart';
import '../widgets/info_cards_section.dart';
import '../widgets/location_map_section.dart';
import '../widgets/tarif_section.dart';
import '../widgets/visitor_reviews_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HomeViewModel>().loadHomeData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Consumer<HomeViewModel>(
          builder: (context, vm, _) {
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => vm.loadHomeData(forceRefresh: true),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const HomeHeader(),
                    const HomeHeroButtons(),
                    const HomeImageCarousel(),
                    const InfoCardsSection(),
                    AboutBedenganCard(
                      description: vm.aboutDescription,
                    ),
                    const TarifSection(),
                    const VisitorReviewsSection(),
                    LocationMapSection(locationInfo: vm.locationInfo),
                    const SizedBox(height: 110),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
