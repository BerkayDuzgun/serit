import 'package:material_ui/material_ui.dart';

bool get supported => false;
Future<void> init(bool Function() canShow) async {}
Future<bool> showInterstitial() async => false;
Future<bool> showRewarded(bool Function() canShow) async => false;
Future<bool> privacyOptionsRequired() async => false;
Future<void> showPrivacyOptions() async {}
Widget banner({bool large = false}) => const SizedBox.shrink();
