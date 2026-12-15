import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:fintrack/app/constants/app_constants.dart';

/// Manages daily financial recording reminders via Flutter Local Notifications.
class NotificationService extends GetxService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  final RxBool isEnabled = false.obs;
  final RxInt reminderHour = 20.obs;
  final RxInt reminderMinute = 0.obs;

  Future<NotificationService> init() async {
    if (!kIsWeb) {
      tz.initializeTimeZones();
      _configureLocalTimezone();

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(initSettings);
    }

    final prefs = await SharedPreferences.getInstance();
    isEnabled.value = prefs.getBool(AppConstants.prefReminderEnabled) ?? false;
    reminderHour.value = prefs.getInt(AppConstants.prefReminderHour) ?? 20;
    reminderMinute.value = prefs.getInt(AppConstants.prefReminderMinute) ?? 0;

    // Jadwalkan ulang agar pengingat lama (yang terjadwal dalam UTC) ikut
    // dikoreksi ke zona waktu perangkat.
    if (!kIsWeb && isEnabled.value) {
      try {
        await _scheduleDaily(
          hour: reminderHour.value,
          minute: reminderMinute.value,
        );
      } catch (e) {
        debugPrint('Gagal menjadwalkan ulang pengingat: $e');
      }
    }

    return this;
  }

  /// Menyetel `tz.local` sesuai zona waktu perangkat. Tanpa ini `tz.local`
  /// bernilai UTC sehingga pengingat berbunyi di jam yang salah.
  void _configureLocalTimezone() {
    final offset = DateTime.now().timeZoneOffset;

    // Zona waktu Indonesia dicocokkan lebih dulu berdasarkan offset.
    const indonesia = {
      7: 'Asia/Jakarta', // WIB
      8: 'Asia/Makassar', // WITA
      9: 'Asia/Jayapura', // WIT
    };
    final id = offset.inMinutes % 60 == 0 ? indonesia[offset.inHours] : null;
    if (id != null) {
      tz.setLocalLocation(tz.getLocation(id));
      return;
    }

    // Selain Indonesia: pakai lokasi mana pun yang offset-nya sama saat ini.
    for (final location in tz.timeZoneDatabase.locations.values) {
      if (tz.TZDateTime.now(location).timeZoneOffset == offset) {
        tz.setLocalLocation(location);
        return;
      }
    }
    // Jika tidak ada yang cocok, biarkan UTC.
  }

  Future<bool> requestPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return true;
    final granted = await androidPlugin.requestNotificationsPermission();
    return granted ?? true;
  }

  Future<void> setReminder({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefReminderEnabled, enabled);
    await prefs.setInt(AppConstants.prefReminderHour, hour);
    await prefs.setInt(AppConstants.prefReminderMinute, minute);

    isEnabled.value = enabled;
    reminderHour.value = hour;
    reminderMinute.value = minute;

    if (kIsWeb) return;

    if (enabled) {
      await requestPermission();
      await _scheduleDaily(hour: hour, minute: minute);
    } else {
      await _plugin.cancel(AppConstants.dailyReminderNotificationId);
    }
  }

  Future<void> _scheduleDaily({
    required int hour,
    required int minute,
  }) async {
    await _plugin.cancel(AppConstants.dailyReminderNotificationId);

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      channelDescription: AppConstants.notificationChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
    );

    await _plugin.zonedSchedule(
      AppConstants.dailyReminderNotificationId,
      'Pengingat FinTrack',
      'Jangan lupa catat pengeluaranmu hari ini!',
      scheduled,
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> showTestNotification() async {
    if (kIsWeb) return;
    await requestPermission();
    const androidDetails = AndroidNotificationDetails(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      channelDescription: AppConstants.notificationChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
    );

    await _plugin.show(
      AppConstants.dailyReminderNotificationId + 1,
      'Pengingat FinTrack',
      'Jangan lupa catat pengeluaranmu hari ini!',
      const NotificationDetails(android: androidDetails),
    );
  }
}
