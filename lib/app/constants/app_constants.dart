/// Application-wide constants for FinTrack.
class AppConstants {
  AppConstants._();

  static const String appName = 'FinTrack';
  static const String tagline = 'Kelola Uang, Atur Masa Depan';

  // Local Database
  static const String dbName = 'fintrack.db';
  static const int dbVersion = 1;

  // SharedPreferences Keys
  static const String prefOnboardingDone = 'onboarding_done';
  static const String prefHideBalance = 'hide_balance';
  static const String prefReminderEnabled = 'reminder_enabled';
  static const String prefReminderHour = 'reminder_hour';
  static const String prefReminderMinute = 'reminder_minute';
  static const String prefLastSyncAt = 'last_sync_at';

  // Notification
  static const int dailyReminderNotificationId = 1001;
  static const String notificationChannelId = 'fintrack_daily_reminder';
  static const String notificationChannelName = 'Pengingat Harian FinTrack';
  static const String notificationChannelDesc =
      'Pengingat harian untuk mencatat pemasukan dan pengeluaran';

  // Input length limits (must match firestore.rules)
  static const int maxUserNameLength = 120;
  static const int maxCategoryNameLength = 60;
  static const int maxDescriptionLength = 500;

  // Transaction & Sync Types
  static const String typeIncome = 'income';
  static const String typeExpense = 'expense';

  static const String syncSynced = 'synced';
  static const String syncPendingCreate = 'pending_create';
  static const String syncPendingUpdate = 'pending_update';
  static const String syncPendingDelete = 'pending_delete';
}
