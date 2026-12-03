class Question {
  const Question({
    required this.text,
    required this.options,
    required this.correctOptionIndex,
  });

  final String text;
  final List<String> options;
  final int correctOptionIndex;

  factory Question.fromMap(Map<String, dynamic> map) => Question(
    text: map['text'] as String? ?? '',
    options: List<String>.from(map['options'] as List? ?? const []),
    correctOptionIndex: (map['correctOptionIndex'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toMap() => {
    'text': text,
    'options': options,
    'correctOptionIndex': correctOptionIndex,
  };
}
