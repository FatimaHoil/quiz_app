import 'question.dart';

class Quiz {
  const Quiz({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.questions,
    this.timeLimitMinutes = 5,
    this.createdBy,
  });

  final String id;
  final String title;
  final String categoryId;
  final List<Question> questions;
  final int timeLimitMinutes;
  final String? createdBy;

  factory Quiz.fromMap(Map<String, dynamic> map) => Quiz(
    id: map['id'] as String? ?? '',
    title: map['title'] as String? ?? '',
    categoryId: map['categoryId'] as String? ?? '',
    timeLimitMinutes: (map['timeLimitMinutes'] as num?)?.toInt() ?? 5,
    createdBy: map['createdBy'] as String?,
    questions: (map['questions'] as List? ?? const [])
        .map((item) => Question.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'categoryId': categoryId,
    'timeLimitMinutes': timeLimitMinutes,
    'createdBy': createdBy,
    'questions': questions.map((question) => question.toMap()).toList(),
  };
}
