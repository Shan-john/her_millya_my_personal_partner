class SystemLog {
  final int? id;
  final String level; // 'info', 'warning', 'error', 'debug'
  final String module;
  final String message;
  final String? data;
  final DateTime timestamp;

  SystemLog({
    this.id,
    required this.level,
    required this.module,
    required this.message,
    this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'level': level,
        'module': module,
        'message': message,
        'data': data,
        'timestamp': timestamp.toIso8601String(),
      };

  factory SystemLog.fromMap(Map<String, dynamic> map) => SystemLog(
        id: map['id'] as int?,
        level: map['level'] as String,
        module: map['module'] as String,
        message: map['message'] as String,
        data: map['data'] as String?,
        timestamp: DateTime.parse(map['timestamp'] as String),
      );

  String get levelEmoji {
    switch (level) {
      case 'info':
        return 'ℹ️';
      case 'warning':
        return '⚠️';
      case 'error':
        return '❌';
      case 'debug':
        return '🔧';
      default:
        return '📝';
    }
  }
}
