import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'config/routes.dart';
import 'providers/auth_provider.dart';
import 'providers/company_provider.dart';
import 'providers/report_provider.dart';
import 'providers/prediction_provider.dart';
import 'providers/analytics_provider.dart';
import 'providers/forecast_provider.dart';
import 'providers/theme_provider.dart';
import 'utils/logger.dart';
import 'widgets/futuristic/cosmic_background.dart';
import 'constants/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppLogger.info('ZMIS App Starting...');

  // Initialize ThemeProvider and load saved theme preference
  final themeProvider = ThemeProvider();
  await themeProvider.loadThemePreference();

  runApp(MyApp(themeProvider: themeProvider));
}

class MyApp extends StatelessWidget {
  final ThemeProvider themeProvider;

  const MyApp({super.key, required this.themeProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CompanyProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => PredictionProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
        ChangeNotifierProvider(create: (_) => ForecastProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'ZMIS - Zambia Mining Intelligence System',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            debugShowCheckedModeBanner: false,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRoutes.generateRoute,
            routes: AppRoutes.getRoutes(),
            builder: (context, child) {
              // Neutral and status colours are runtime getters that follow the theme,
              // so when the mode changes every widget is rebuilt once.
              final dark = Theme.of(context).brightness == Brightness.dark;
              if (AppColors.isDark != dark) {
                AppColors.isDark = dark;
                WidgetsBinding.instance.addPostFrameCallback((_) => _rebuildAll(context));
              }
              return CosmicBackground(child: child);
            },
          );
        },
      ),
    );
  }
}

void _rebuildAll(BuildContext context) {
  void rebuild(Element el) {
    el.markNeedsBuild();
    el.visitChildren(rebuild);
  }

  if (context.mounted) (context as Element).visitChildren(rebuild);
}
