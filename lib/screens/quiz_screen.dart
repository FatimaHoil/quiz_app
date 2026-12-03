import 'dart:async';

import 'package:flutter/material.dart';

import '../models/attempt.dart';
import '../models/quiz.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.quiz});
  final Quiz quiz;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _questionIndex = 0;
  int? _selectedOption;
  bool _finished = false;
  late final List<int?> _answers = List<int?>.filled(
    widget.quiz.questions.length,
    null,
  );
  late int _secondsLeft = widget.quiz.timeLimitMinutes * 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        timer.cancel();
        _finish();
      } else if (mounted) {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_finished || !mounted) return;
    _finished = true;
    _timer?.cancel();
    var score = 0;
    for (var i = 0; i < widget.quiz.questions.length; i++) {
      if (_answers[i] == widget.quiz.questions[i].correctOptionIndex) score++;
    }
    final total = widget.quiz.questions.length;

    // Guarda el resultado en el historial del jugador (si falla, no pasa nada).
    final user = AuthService.instance.currentUser;
    if (user != null) {
      FirestoreService.instance
          .saveAttempt(
            user.uid,
            Attempt(
              quizId: widget.quiz.id,
              quizTitle: widget.quiz.title,
              score: score,
              total: total,
              createdAt: DateTime.now(),
            ),
          )
          .catchError((_) {});
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          score: score,
          total: total,
          quizTitle: widget.quiz.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.quiz.questions[_questionIndex];
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');
    final isLast = _questionIndex == widget.quiz.questions.length - 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '$minutes:$seconds',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: (_questionIndex + 1) / widget.quiz.questions.length,
              ),
              const SizedBox(height: 20),
              Text(
                'Pregunta ${_questionIndex + 1} de ${widget.quiz.questions.length}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(
                question.text,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: RadioGroup<int>(
                    groupValue: _selectedOption,
                    onChanged: (value) =>
                        setState(() => _selectedOption = value),
                    child: Column(
                      children: List.generate(
                        question.options.length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            color: _selectedOption == index
                                ? Theme.of(context).colorScheme.primaryContainer
                                : Colors.white,
                            child: RadioListTile<int>(
                              value: index,
                              title: Text(question.options[index]),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              FilledButton(
                onPressed: _selectedOption == null
                    ? null
                    : () {
                        _answers[_questionIndex] = _selectedOption;
                        if (isLast) {
                          _finish();
                        } else {
                          setState(() {
                            _questionIndex++;
                            _selectedOption = _answers[_questionIndex];
                          });
                        }
                      },
                child: Text(isLast ? 'Ver resultado' : 'Siguiente'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
