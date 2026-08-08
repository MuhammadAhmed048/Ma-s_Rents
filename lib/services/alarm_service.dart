import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'background_worker.dart';

class AlarmService {
  static Future<void> scheduleMonthlyAlarms() async {
    await AndroidAlarmManager.initialize();

    final List<int> hours = [8, 11, 14, 17, 20, 23];
    
    final now = DateTime.now();

    for (int i = 0; i < hours.length; i++) {
      int targetHour = hours[i];
      DateTime startAt = DateTime(now.year, now.month, now.day, targetHour, 0, 0);
      
      // If the time has already passed today, start from tomorrow
      if (startAt.isBefore(now)) {
        startAt = startAt.add(const Duration(days: 1));
      }

      await AndroidAlarmManager.periodic(
        const Duration(hours: 24),
        i, // Alarm IDs 0, 1, 2, 3, 4, 5
        checkAndSendReminders,
        startAt: startAt,
        exact: true,
        wakeup: true,
        rescheduleOnReboot: true,
      );
    }
  }
}
