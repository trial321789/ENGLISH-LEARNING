enum QuestionKind { mcq, fillBlank, write }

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
  });

  final QuestionKind kind;
  final String prompt;
  final List<String> options;
  final int? correctIndex;
  final String answer;
  final String hintEn;
  final String hintTa;
  final String explanation;

  bool get hasOptions => options.isNotEmpty;

  factory Question.fromJson(Map<String, dynamic> json, QuestionKind kind) {
    return Question(
      kind: kind,
      prompt: json['prompt'] as String? ?? '',
      options: (json['options'] as List<dynamic>? ?? const [])
          .map((option) => option.toString())
          .toList(),
      correctIndex: json['correctIndex'] as int?,
      answer: json['answer'] as String? ?? '',
      hintEn: json['hintEn'] as String? ?? '',
      hintTa: json['hintTa'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
    );
  }
}
