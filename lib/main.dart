import 'package:flutter/material.dart';

import 'router.dart';
import 'services/location_service.dart';
import 'state/app_settings.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const RepairApp());
}

class RepairApp extends StatefulWidget {
  const RepairApp({super.key});

  @override
  State<RepairApp> createState() => _RepairAppState();
}

class _RepairAppState extends State<RepairApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Тохиргооноос location-ийг асаагаад буцахад дахин шалгана.
    if (state == AppLifecycleState.resumed &&
        !locationState.hasPosition &&
        locationState.permissionDenied) {
      locationState.request();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: appSettings,
    builder: (context, _) {
      appSettings.load();
      return MaterialApp.router(
        title: 'Засвар & Сэлбэг',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: appSettings.mode,
        routerConfig: router,
      );
    },
  );
}
