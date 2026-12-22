import 'package:material_ui/material_ui.dart';

bool get supported => false;
Future<void> init() async {}
Future<bool> showInterstitial() async => false;
Future<bool> showRewarded() async => false;
Future<bool> privacyOptionsRequired() async => false;
Future<void> showPrivacyOptions() async {}
Widget banner() => const SizedBox.shrink();
