class EmotionState {
  final String emotion;
  final double confidence;
  final DateTime detectedAt;

  EmotionState({
    required this.emotion,
    this.confidence = 0.5,
    DateTime? detectedAt,
  }) : detectedAt = detectedAt ?? DateTime.now();

  String get emoji {
    switch (emotion.toLowerCase()) {
      case 'happy':
        return '😊';
      case 'sad':
        return '😢';
      case 'angry':
        return '😠';
      case 'excited':
        return '🤩';
      case 'bored':
        return '😐';
      case 'anxious':
        return '😰';
      case 'loving':
        return '🥰';
      case 'curious':
        return '🤔';
      case 'playful':
        return '😄';
      case 'grateful':
        return '🙏';
      default:
        return '😊';
    }
  }

  String get label {
    return emotion[0].toUpperCase() + emotion.substring(1);
  }

  factory EmotionState.neutral() => EmotionState(emotion: 'neutral');
}
