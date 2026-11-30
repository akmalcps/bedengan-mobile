import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/app_routes.dart';
import 'features/ai_assistant/data/repositories/ai_chat_repository.dart';
import 'features/ai_assistant/presentation/viewmodels/ai_chat_viewmodel.dart';
import 'features/ground_camping/data/repositories/ground_repository.dart';
import 'features/ground_camping/presentation/viewmodels/ground_viewmodel.dart';
import 'features/home/data/repositories/home_repository.dart';
import 'features/home/presentation/viewmodels/home_viewmodel.dart';
import 'features/katalog/data/repositories/katalog_repository.dart';
import 'features/katalog/presentation/viewmodels/katalog_viewmodel.dart';
import 'features/panduan/data/repositories/panduan_repository.dart';
import 'features/panduan/presentation/viewmodels/panduan_viewmodel.dart';
import 'features/splash/presentation/screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BedenganApp());
}

class BedenganApp extends StatelessWidget {
  const BedenganApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AiChatViewModel>(
          create: (_) => AiChatViewModel(repository: AiChatRepository()),
        ),
        ChangeNotifierProvider<GroundViewModel>(
          create: (_) => GroundViewModel(repository: GroundRepository()),
        ),
        ChangeNotifierProvider<KatalogViewModel>(
          create: (_) => KatalogViewModel(repository: KatalogRepository()),
        ),
        ChangeNotifierProvider<HomeViewModel>(
          create: (_) => HomeViewModel(repository: HomeRepository()),
        ),
        ChangeNotifierProvider<PanduanViewModel>(
          create: (_) => PanduanViewModel(repository: PanduanRepository()),
        ),
      ],
      child: MaterialApp(
        title: 'Bedengan Xplore',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}
