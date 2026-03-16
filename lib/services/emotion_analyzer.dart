import '../models/emotion_state.dart';

class EmotionAnalyzer {
  // Keyword-based emotion detection
  static final Map<String, List<String>> _emotionKeywords = {
    'happy': [
      'happy', 'great', 'awesome', 'amazing', 'wonderful', 'fantastic',
      'love', 'excited', 'yay', 'haha', 'lol', 'good', 'perfect',
      'beautiful', 'brilliant', 'excellent', 'joy', 'glad', 'delighted',
    ],
    'sad': [
      'sad', 'unhappy', 'depressed', 'down', 'terrible', 'awful',
      'miserable', 'crying', 'cry', 'hurt', 'pain', 'lonely',
      'heartbroken', 'disappointed', 'miss', 'lost', 'grief',
    ],
    'angry': [
      'angry', 'mad', 'furious', 'annoyed', 'frustrated', 'hate',
      'pissed', 'irritated', 'rage', 'upset', 'stupid', 'ridiculous',
      'unfair', 'disgusting',
    ],
    'excited': [
      'excited', 'thrilled', 'cant wait', "can't wait", 'omg', 'wow',
      'incredible', 'unbelievable', 'mind blown', 'let\'s go', 'pumped',
    ],
    'bored': [
      'bored', 'boring', 'nothing to do', 'meh', 'whatever', 'blah',
      'dull', 'uninteresting', 'tired of',
    ],
    'anxious': [
      'anxious', 'worried', 'nervous', 'scared', 'afraid', 'fear',
      'panic', 'stress', 'stressed', 'overwhelmed', 'pressure',
      'uncertain', 'tense',
    ],
    'loving': [
      'love you', 'miss you', 'care about', 'adore', 'cherish',
      'appreciate', 'grateful', 'thankful', 'sweet', 'darling',
    ],
    'curious': [
      'wonder', 'curious', 'interesting', 'how does', 'what if',
      'why', 'explain', 'tell me about', 'learn',
    ],
    'playful': [
      'hehe', 'play', 'game', 'fun', 'joke', 'prank', 'silly',
      'tease', 'challenge', 'bet you',
    ],
  };

  // Emoji-based detection
  static final Map<String, List<String>> _emotionEmojis = {
    'happy': ['😊', '😄', '😃', '🥳', '😁', '🎉', '✨', '💫', '🌟'],
    'sad': ['😢', '😭', '😞', '😔', '💔', '🥺', '😿'],
    'angry': ['😠', '😡', '🤬', '💢', '👿'],
    'excited': ['🤩', '🔥', '💥', '🚀', '⚡', '🎊'],
    'loving': ['❤️', '💕', '💗', '🥰', '😍', '💖', '💛', '💝'],
    'playful': ['😜', '😝', '🤪', '😏', '🎮', '🃏'],
    'anxious': ['😰', '😥', '😓', '🫣', '😬'],
  };

  static EmotionState analyze(String text) {
    final lowerText = text.toLowerCase();
    final scores = <String, double>{};

    // Keyword analysis
    for (final entry in _emotionKeywords.entries) {
      double score = 0;
      for (final keyword in entry.value) {
        if (lowerText.contains(keyword)) {
          score += 1.0;
        }
      }
      scores[entry.key] = score;
    }

    // Emoji analysis
    for (final entry in _emotionEmojis.entries) {
      for (final emoji in entry.value) {
        if (text.contains(emoji)) {
          scores[entry.key] = (scores[entry.key] ?? 0) + 1.5;
        }
      }
    }

    // Punctuation analysis
    if (text.contains('!!!') || text.contains('!!')) {
      scores['excited'] = (scores['excited'] ?? 0) + 1.0;
    }
    if (text.contains('...')) {
      scores['sad'] = (scores['sad'] ?? 0) + 0.5;
      scores['anxious'] = (scores['anxious'] ?? 0) + 0.5;
    }
    if (text == text.toUpperCase() && text.length > 3) {
      scores['excited'] = (scores['excited'] ?? 0) + 0.5;
      scores['angry'] = (scores['angry'] ?? 0) + 0.5;
    }

    // Find dominant emotion
    String dominant = 'neutral';
    double maxScore = 0;
    double totalScore = 0;

    for (final entry in scores.entries) {
      totalScore += entry.value;
      if (entry.value > maxScore) {
        maxScore = entry.value;
        dominant = entry.key;
      }
    }

    if (maxScore == 0) {
      return EmotionState.neutral();
    }

    final confidence = totalScore > 0 ? (maxScore / totalScore).clamp(0.0, 1.0) : 0.5;

    return EmotionState(
      emotion: dominant,
      confidence: confidence,
    );
  }
}
