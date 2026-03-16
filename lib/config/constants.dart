class AppConstants {
  // App Info
  static const String appName = 'Millya';
  static const String appTagline = 'Your AI Companion';
  static const String aiName = 'Millya';
  static const String appVersion = '1.0.0';

  // API
  static const String backendBaseUrl = 'http://10.0.2.2:8000'; // Android emulator localhost
  static const String chatEndpoint = '/api/chat';
  static const String memoryEndpoint = '/api/memory';
  static const String healthEndpoint = '/api/health';

  // Idle Thresholds (minutes)
  static const int idleCasualCheckin = 30;
  static const int idleInterestMessage = 120;
  static const int idlePlayfulNudge = 360;
  static const int idleCaringMessage = 720;

  // Memory
  static const int maxMemoriesInContext = 5;
  static const int maxRecentMessages = 20;
  static const double memoryImportanceThreshold = 0.3;

  // Logs
  static const int maxLogEntries = 1000;
  static const int logRetentionDays = 7;

  // Voice
  static const double defaultSpeechRate = 0.5;
  static const double defaultPitch = 1.0;
  static const double defaultVolume = 1.0;

  // Database
  static const String dbName = 'millya_companion.db';
  static const int dbVersion = 1;

  // Conversation
  static const int typingDelayMs = 800;
  static const int maxMessageLength = 2000;
}
