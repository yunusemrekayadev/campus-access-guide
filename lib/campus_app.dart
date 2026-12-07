import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/preferences.dart';
import 'core/theme.dart';
import 'features/campus/domain/campus_repository.dart';
import 'features/campus/presentation/campus_controller.dart';
import 'features/campus/presentation/campus_widgets.dart';
import 'features/campus/presentation/guide_pages.dart';
import 'features/campus/presentation/settings_page.dart';
import 'l10n/app_localizations.dart';

class CampusApp extends StatefulWidget {
  const CampusApp({required this.services, super.key});
  final GetIt services;

  @override
  State<CampusApp> createState() => _CampusAppState();
}

class _CampusAppState extends State<CampusApp> {
  final _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, state) =>
            CampusGuide(buildingCode: state.uri.queryParameters['building']),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const CampusSettingsPage()),
      GoRoute(
        path: '/building/:code',
        builder: (_, state) =>
            BuildingPage(code: state.pathParameters['code']!),
      ),
    ],
    errorBuilder: (_, _) => const CampusGuide(),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => widget.services<AppPreferences>()),
      ChangeNotifierProvider(
        create: (_) =>
            CampusController(widget.services<CampusRepository>())..load(),
      ),
    ],
    child: Consumer<AppPreferences>(
      builder: (context, preferences, _) => MaterialApp.router(
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
        theme: campusTheme(Brightness.light),
        darkTheme: campusTheme(Brightness.dark),
        themeMode: preferences.theme,
        locale: Locale(preferences.language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        onGenerateTitle: (context) => context.strings.appTitle,
      ),
    ),
  );
}
