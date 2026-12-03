import 'package:flutter/material.dart';

import '../models/attempt.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String _date(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Mi historial')),
      body: user == null
          ? const Center(child: Text('Inicia sesión para ver tu historial.'))
          : StreamBuilder<List<Attempt>>(
              stream: FirestoreService.instance.attempts(user.uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No se pudo cargar el historial.\n\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final attempts = snapshot.data!;
                if (attempts.isEmpty) {
                  return const Center(
                    child: Text('Aún no has resuelto ningún cuestionario.'),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: attempts.length,
                  itemBuilder: (context, index) {
                    final a = attempts[index];
                    final good = a.percentage >= 60;
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: good
                              ? Colors.green.shade100
                              : Colors.orange.shade100,
                          child: Text('${a.percentage}%'),
                        ),
                        title: Text(a.quizTitle),
                        subtitle: Text(
                          '${a.score} de ${a.total} correctas · ${_date(a.createdAt)}',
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
