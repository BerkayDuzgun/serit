import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;

const _id = 1;
final _plugin = FlutterLocalNotificationsPlugin();
Future<void>? _ready;

bool get supported => Platform.isAndroid && !Platform.environment.containsKey('FLUTTER_TEST');

Future<void> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(android: AndroidInitializationSettings('ic_bildirim')));

AndroidFlutterLocalNotificationsPlugin get _android =>
    _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()!;

Future<bool> allowed() async => await _android.areNotificationsEnabled() ?? false;

Future<bool> requestPermission() async => await _android.requestNotificationsPermission() ?? false;

Future<void> cancel() => _plugin.cancel(id: _id);

/// [first] anından başlayarak her gün aynı saatte. Kesin alarm izni istemez; birkaç dakika kayabilir.
Future<void> schedule(DateTime first) async {
  await _init();
  // Sonraki günleri Android, saat diliminin adına bakarak kendisi hesaplar. Bu yüzden
  // büyük saat dilimi veritabanını yüklemeye gerek yok; ad ve o günkü fark yeterli.
  final zone = tz.Location((await FlutterTimezone.getLocalTimezone()).identifier, const [], const [],
      [tz.TimeZone(first.timeZoneOffset, isDst: false, abbreviation: first.timeZoneName)]);
  await _plugin.zonedSchedule(
    id: _id,
    title: 'Bugünkü çalışma',
    body: 'Birkaç soruyla günlük hedefine yaklaş.',
    scheduledDate: tz.TZDateTime.from(first, zone),
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails('hatirlatma', 'Günlük hatırlatma',
          channelDescription: 'Seçtiğin saatte günde bir çalışma hatırlatması'),
    ),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    matchDateTimeComponents: DateTimeComponents.time,
  );
}
