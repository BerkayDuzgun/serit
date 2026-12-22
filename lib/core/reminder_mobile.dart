import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;

import 'reminder.dart' show reminderDays;

final _plugin = FlutterLocalNotificationsPlugin();
Future<void>? _ready;

bool get supported => Platform.isAndroid && !Platform.environment.containsKey('FLUTTER_TEST');

Future<void> _init() => _ready ??= _plugin.initialize(
  settings: const InitializationSettings(android: AndroidInitializationSettings('ic_bildirim')),
);

AndroidFlutterLocalNotificationsPlugin get _android =>
    _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()!;

Future<bool> allowed() async => await _android.areNotificationsEnabled() ?? false;

Future<bool> requestPermission() async => await _android.requestNotificationsPermission() ?? false;

Future<void> cancel() async {
  for (var i = 1; i <= reminderDays; i++) {
    await _plugin.cancel(id: i);
  }
}

/// Her gün için ayrı, tek seferlik bildirim kurar. Android'in günlük yinelemesi başlangıç gününü
/// yok sayıp aynı akşam çaldığı için kullanılmaz. Kesin alarm izni istemez; birkaç dakika kayabilir.
Future<void> schedule(List<DateTime> times) async {
  await _init();
  final name = (await FlutterTimezone.getLocalTimezone()).identifier;
  for (final (i, t) in times.indexed) {
    // Büyük saat dilimi veritabanını yüklemeye gerek yok; ad ve o günkü fark yeterli.
    final zone = tz.Location(name, const [], const [], [
      tz.TimeZone(t.timeZoneOffset, isDst: false, abbreviation: t.timeZoneName),
    ]);
    await _plugin.zonedSchedule(
      id: i + 1,
      title: 'Bugünkü çalışma',
      body: 'Birkaç soruyla günlük hedefine yaklaş.',
      scheduledDate: tz.TZDateTime.from(t, zone),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'hatirlatma',
          'Günlük hatırlatma',
          channelDescription: 'Seçtiğin saatte günde bir çalışma hatırlatması',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
