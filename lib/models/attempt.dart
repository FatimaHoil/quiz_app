import 'package:cloud_firestore/cloud_firestore.dart';

class Attempt {
  const Attempt({
    this.id = '',
    required this.quizId,
    required this.quizTitle,
    required this.score,
    required this.total,
    required this.createdAt,
  });

  final String id;
  final String quizId;
  final String quizTitle;
  final int score;
  final int total;
  final DateTime createdAt;

  int get percentage => total == 0 ? 0 : ((score / total) * 100).round();

  factory Attempt.fromMap(String id, Map<String, dynamic> map) => Attempt(
    id: id,
    quizId: map['quizId'] as String? ?? '',
    quizTitle: map['quizTitle'] as String? ?? '',
    score: (map['score'] as num?)?.toInt() ?? 0,
    total: (map['total'] as num?)?.toInt() ?? 0,
    createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'quizId': quizId,
    'quizTitle': quizTitle,
    'score': score,
    'total': total,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}
