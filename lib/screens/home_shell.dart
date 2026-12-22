import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import '../core/ads.dart';
import '../theme.dart';
import 'home.dart';
import 'onboarding.dart';
import 'progress.dart';
import 'signs.dart';
import 'study.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: systemBars(context, context.c.surfaceContainerLowest),
        child: PopScope(
          canPop: tab == 0,
          onPopInvokedWithResult: (did, _) {
            if (!did) setState(() => tab = 0);
          },
          child: Scaffold(
            body: SafeArea(
              bottom: false,
              child: IndexedStack(
                  index: tab, children: const [HomeTab(), StudyTab(), SignsTab(), ProgressTab()]),
            ),
            bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
              const BannerSlot(),
              NavigationBar(
                selectedIndex: tab,
                onDestinationSelected: (i) => setState(() => tab = i),
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.today_outlined), selectedIcon: Icon(Icons.today), label: 'Bugün'),
                  NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Çalış'),
                  NavigationDestination(icon: Icon(Icons.warning_amber), selectedIcon: Icon(Icons.warning), label: 'Levhalar'),
                  NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'İlerleme'),
                ],
              ),
            ]),
          ),
        ),
      );
}
