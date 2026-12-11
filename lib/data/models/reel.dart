import 'question.dart';

enum ReelType { hook, concept, example, mcq, fillBlank, write, result, paywall }

class ExampleLine {
  const ExampleLine({required this.en, required this.ta});

  final String en;
  final String ta;

  factory ExampleLine.fromJson(Map<String, dynamic> json) {
    return ExampleLine(
      en: json['en'] as String? ?? '',
      ta: json['ta'] as String? ?? '',
    );
  }
}

class Reel {
  const Reel({
    required this.id,
    required this.type,
    this.title,
    this.body,
    this.formula,
    this.tamilHint,
    this.examples = const [],
    this.question,
    this.xp = 0,
  });

  final String id;
  final ReelType type;
  final String? title;
  final String? body;
  final String? formula;
  final String? tamilHint;
  final List<ExampleLine> examples;
  final Question? question;
  final int xp;

  bool get isQuestion =>
      type == ReelType.mcq ||
      type == ReelType.fillBlank ||
      type == ReelType.write;

  factory Reel.fromJson(Map<String, dynamic> json) {
    final type = _typeFromString(json['type'] as String? ?? 'concept');

    QuestionKind? kind;
    switch (type) {
      case ReelType.mcq:
        kind = QuestionKind.mcq;
        break;
      case ReelType.fillBlank:
        kind = QuestionKind.fillBlank;
        break;
      case ReelType.write:
        kind = QuestionKind.write;
        break;
      default:
        kind = null;
    }

    return Reel(
      id: json['id'] as String? ?? '',
      type: type,
      title: json['title'] as String?,
      body: json['body'] as String?,
      formula: json['formula'] as String?,
      tamilHint: json['tamilHint'] as String?,
      examples: (json['examples'] as List<dynamic>? ?? const [])
          .map((example) => ExampleLine.fromJson(example as Map<String, dynamic>))
          .toList(),
      question: kind == null
          ? null
          : Question.fromJson(
              json['question'] as Map<String, dynamic>? ?? const {},
              kind,
            ),
      xp: json['xp'] as int? ?? 10,
    );
  }

  static ReelType _typeFromString(String value) {
    switch (value) {
      case 'hook':
        return ReelType.hook;
      case 'example':
        return ReelType.example;
      case 'mcq':
        return ReelType.mcq;
      case 'fillBlank':
        return ReelType.fillBlank;
      case 'write':
        return ReelType.write;
      case 'result':
        return ReelType.result;
      case 'paywall':
        return ReelType.paywall;
      case 'concept':
      default:
        return ReelType.concept;
    }
  }

  factory Reel.paywall() =>
      const Reel(id: 'app-paywall', type: ReelType.paywall, xp: 0);
}
