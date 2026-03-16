class ActivityLog {
  final int? id;
  final String activityType; // 'app_open', 'chat', 'voice', 'idle', 'away'
  final String description;
  final int durationSeconds;
  final DateTime timestamp;

  ActivityLog({
    this.id,
    required this.activityType,
    required this.description,
    this.durationSeconds = 0,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'activity_type': activityType,
        'description': description,
        'duration_seconds': durationSeconds,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ActivityLog.fromMap(Map<String, dynamic> map) => ActivityLog(
        id: map['id'] as int?,
        activityType: map['activity_type'] as String,
        description: map['description'] as String,
        durationSeconds: map['duration_seconds'] as int? ?? 0,
        timestamp: DateTime.parse(map['timestamp'] as String),
      );

  String get typeEmoji {
    switch (activityType) {
      case 'app_open':
        return '📱';
      case 'chat':
        return '💬';
      case 'voice':
        return '🎤';
      case 'idle':
        return '😴';
      case 'away':
        return '🚶';
      default:
        return '📋';
    }
  }

  String get typeLabel {
    switch (activityType) {
      case 'app_open':
        return 'App Opened';
      case 'chat':
        return 'Chat Session';
      case 'voice':
        return 'Voice Chat';
      case 'idle':
        return 'Idle';
      case 'away':
        return 'Away';
      default:
        return activityType;
    }
  }
}
