import 'dart:io';

import 'package:in_app_review/in_app_review.dart';

bool get supported => Platform.isAndroid && !Platform.environment.containsKey('FLUTTER_TEST');
Future<bool> available() => InAppReview.instance.isAvailable();
Future<void> request() => InAppReview.instance.requestReview();
