import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_router.dart';

import 'core/constants.dart';
import 'core/theme/theme_provider.dart';
import 'core/theme.dart';




import 'features/welcome/welcome_page.dart';
import 'features/test_image/test_image_page.dart';
import 'features/analyzing/analyzing_page.dart';
import 'features/result/result_page.dart';
import 'features/learn/learn_more_page.dart';
import 'features/maps/donation_map_page.dart';
import 'features/settings/settings_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const HemaTypeApp(),
    ),
  );
}

class HemaTypeApp extends StatelessWidget {
  const HemaTypeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          title: 'HemaType',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          theme: lightTheme,
          darkTheme: darkTheme,
          initialRoute: AppRoutes.welcome,
          routes: {
            AppRoutes.welcome: (_) => const WelcomePage(),
            AppRoutes.testImage: (_) => const TestImagePage(),
            AppRoutes.analyzing: (_) => const AnalyzingPage(),
            AppRoutes.result: (_) => const ResultPage(),
            AppRoutes.learnMore: (_) => const LearnMorePage(),
            AppRoutes.donationMap: (context) => const DonationMapPage(),
            AppRoutes.settings: (_) => const SettingsPage(),
          },
        );
      },
    );
  }
}
