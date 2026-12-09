import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

final class LocalNotice {
  const new({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
  });
  final int id;
  final DateTime at;
  final String title;
  final String body;
}

/// Local reminders (NTF). The system permission is asked only after the
/// learner picked a time themself («الصلاحية في وقتها»).
abstract interface class NotificationService {
  Future<bool> requestPermission();
  Future<void> replaceAll(List<LocalNotice> notices);
  Future<void> cancelAll();
}

class DeviceNotificationService implements NotificationService {
  new({required this._logger});

  final AppLogger _logger;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const AndroidNotificationDetails _android = AndroidNotificationDetails(
    'daily_learning',
    'تذكير المذاكرة',
    channelDescription: 'تذكير واحد في اليوم في الوقت اللي اخترته',
  );

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final granted =
        await android?.requestNotificationsPermission() ??
        await ios?.requestPermissions(alert: true, sound: true) ??
        false;
    return granted;
  }

  @override
  Future<void> replaceAll(List<LocalNotice> notices) async {
    await _init();
    await _plugin.cancelAll();
    for (final n in notices) {
      try {
        await _plugin.zonedSchedule(
          id: n.id,
          title: n.title,
          body: n.body,
          scheduledDate: tz.TZDateTime.from(n.at, tz.local),
          notificationDetails: const NotificationDetails(
            android: _android,
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } on Object catch (e) {
        _logger.warn('schedule failed', {'failure': '${e.runtimeType}'});
      }
    }
  }

  @override
  Future<void> cancelAll() async {
    await _init();
    await _plugin.cancelAll();
  }
}
