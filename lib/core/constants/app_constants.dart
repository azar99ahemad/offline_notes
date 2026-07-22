class AppConstants {
  static const String appName = 'Notes App';
  static const String appVersion = '1.0.0';

  // Box names
  static const String notesBox = 'notes';
  static const String syncQueueBox = 'sync_queue';

  // Keys
  static const String lastSyncKey = 'last_sync';

  // Limits
  static const int maxRetryAttempts = 3;
  static const int syncIntervalMinutes = 15;

  // UI
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
}
