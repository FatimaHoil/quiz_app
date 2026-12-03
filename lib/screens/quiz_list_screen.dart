import 'package:flutter/material.dart';

import '../models/quiz.dart';
import '../services/firestore_service.dart';
import 'quiz_screen.dart';

class QuizListScreen extends StatefulWidget {
  const QuizListScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });
  final String categoryId;
  final String categoryName;

  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  late final Stream<List<Quiz>> _quizzes = FirestoreService.instance
      .quizzesByCategory(widget.categoryId);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.categoryName)),
      body: StreamBuilder<List<Quiz>>(
        stream: _quizzes,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('No se pudieron cargar los cuestionarios.'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final quizzes = snapshot.data!
              .where((q) => q.questions.isNotEmpty)
              .toList();
          if (quizzes.isEmpty) {
            return const Center(
              child: Text('Todavía no hay cuestionarios en esta categoría.'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: quizzes.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final quiz = quizzes[index];
              return Card(
                color: Colors.white,
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.quiz_outlined)),
                  title: Text(
                    quiz.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${quiz.questions.length} preguntas · ${quiz.timeLimitMinutes} min',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => QuizScreen(quiz: quiz)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
