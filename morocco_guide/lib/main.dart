import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/app_theme.dart';
import 'routes/app_router.dart';
import 'services/app_settings_service.dart';
import 'services/app_texts.dart';
import 'services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService.init();
  await AppSettingsService.instance.load();
  runApp(const MoroccoGuideApp());
}

class MoroccoGuideApp extends StatefulWidget {
  const MoroccoGuideApp({super.key});

  @override
  State<MoroccoGuideApp> createState() => _MoroccoGuideAppState();
}

class _MoroccoGuideAppState extends State<MoroccoGuideApp> {
  final _settings = AppSettingsService.instance;

  @override
  void initState() {
    super.initState();
    _settings.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppTexts.t('appName'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: _settings.themeMode,
      locale: Locale(_settings.language),
      supportedLocales: const [
        Locale('fr'),
        Locale('en'),
        Locale('ar'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: AppRouter.router,
    );
  }
}