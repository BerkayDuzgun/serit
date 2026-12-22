import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/backup.dart';
import 'core/reminder.dart';
import 'core/store.dart';
import 'data/bank.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Barlow'], await rootBundle.loadString('assets/fonts/OFL.txt'));
    yield LicenseEntryWithLineBreaks(
        ['Trafik levhası görselleri'], await rootBundle.loadString('assets/levhalar/KAYNAKLAR.txt'));
  });
  final prefs = await SharedPreferences.getInstance();
  AppStore.I = AppStore(prefs, await QuestionBank.load());
  runApp(const SeritApp());
  unawaited(Reminder.start(doneToday: _goalReached));
}

bool get _goalReached => AppStore.I.solvedToday >= AppStore.I.dailyGoal;

class SeritApp extends StatefulWidget {
  const SeritApp({super.key});
  @override
  State<SeritApp> createState() => _SeritAppState();
}

class _SeritAppState extends State<SeritApp> with WidgetsBindingObserver {
  // Yedek geri yüklenince uygulama yeni kayıtla baştan kurulur.
  var _appKey = UniqueKey();
  var _messenger = GlobalKey<ScaffoldMessengerState>();

  void _onRestored() {
    setState(() {
      _appKey = UniqueKey();
      _messenger = GlobalKey<ScaffoldMessengerState>();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        _messenger.currentState?.showSnackBar(const SnackBar(content: Text('Yedek geri yüklendi.'))));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Backup.restored.addListener(_onRestored);
  }

  @override
  void dispose() {
    Backup.restored.removeListener(_onRestored);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.resumed) AppStore.I.refreshDay();
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) AppStore.I.flush();
    if (state == AppLifecycleState.paused) unawaited(Reminder.refresh(doneToday: _goalReached));
    if (state == AppLifecycleState.resumed) unawaited(Reminder.start(doneToday: _goalReached));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return ListenableBuilder(
      listenable: s,
      builder: (_, _) => MaterialApp(
        key: _appKey,
        scaffoldMessengerKey: _messenger,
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
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: systemBars(context, context.c.surface),
            child: MediaQuery(data: mq.copyWith(textScaler: TextScaler.linear(scale)), child: child!),
          );
        },
        home: s.onboarded ? const HomeShell() : const Onboarding(),
      ),
    );
  }
}
