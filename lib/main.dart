import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/ads.dart';
import 'core/store.dart';
import 'data/bank.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Barlow'], await rootBundle.loadString('assets/fonts/OFL.txt'));
    yield LicenseEntryWithLineBreaks(
        ['Trafik levhası görselleri'], await rootBundle.loadString('assets/levhalar/KAYNAKLAR.txt'));
  });
  final prefs = await SharedPreferences.getInstance();
  AppStore.I = AppStore(prefs, await QuestionBank.load());
  runApp(const SeritApp());
}

class SeritApp extends StatefulWidget {
  const SeritApp({super.key});
  @override
  State<SeritApp> createState() => _SeritAppState();
}

class _SeritAppState extends State<SeritApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Tanıtım ekranı reklam izni penceresiyle bölünmesin.
    if (AppStore.I.onboarded) unawaited(Ads.init());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) AppStore.I.flush();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return ListenableBuilder(
      listenable: s,
      builder: (_, _) => MaterialApp(
        title: 'Şerit',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: s.themeMode,
        locale: const Locale('tr'),
        supportedLocales: const [Locale('tr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          final scale = (mq.textScaler.scale(16) / 16 * s.textScale).clamp(0.85, 2.0);
          return MediaQuery(data: mq.copyWith(textScaler: TextScaler.linear(scale)), child: child!);
        },
        home: s.onboarded ? const HomeShell() : const Onboarding(),
      ),
    );
  }
}
