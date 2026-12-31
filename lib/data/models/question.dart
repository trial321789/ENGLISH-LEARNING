enum QuestionKind { mcq, fillBlank, write, dragDrop, matching }

/// One left→right pair for a matching question.
class MatchPair {
  const MatchPair({required this.left, required this.right});
  final String left;
  final String right;
  factory MatchPair.fromJson(Map<String, dynamic> json) => MatchPair(
        left: json['left'] as String? ?? '',
        right: json['right'] as String? ?? '',
      );
}

class Question {
  const Question({
    required this.kind,
    required this.prompt,
    this.options = const [],
    this.correctIndex,
    required this.answer,
    this.hintEn = '',
    this.hintTa = '',
    this.explanation = '',
    this.pairs = const [],
    this.rightShuffled = const [],
    this.tokens = const [],
    this.answerTokens = const [],
  });

  final QuestionKind kind;
  final String prompt;
  final List<String> options;
  final int? correctIndex;
  final String answer;
  final String hintEn;
  final String hintTa;
  final String explanation;

  /// matching: correct left→right pairs.
  final List<MatchPair> pairs;
  /// matching: right-hand side in display order (shuffled in JSON).
  final List<String> rightShuffled;
  /// dragDrop: word chips in display order.
  final List<String> tokens;
  /// dragDrop: chips in correct sentence order.
  final List<String> answerTokens;

  bool get hasOptions => options.isNotEmpty;

  factory Question.fromJson(Map<String, dynamic> json, QuestionKind kind) {
    List<String> strList(String k) => (json[k] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();
    return Question(
      kind: kind,
      prompt: json['prompt'] as String? ?? '',
      options: strList('options'),
      correctIndex: json['correctIndex'] as int?,
      answer: json['answer'] as String? ?? '',
      hintEn: json['hintEn'] as String? ?? '',
      hintTa: json['hintTa'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      pairs: (json['pairs'] as List<dynamic>? ?? const [])
          .map((e) => MatchPair.fromJson(e as Map<String, dynamic>))
          .toList(),
      rightShuffled: strList('rightShuffled'),
      tokens: strList('tokens'),
      answerTokens: strList('answerTokens'),
    );
  }
}
