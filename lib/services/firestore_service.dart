import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/default_data.dart';
import '../models/attempt.dart';
import '../models/category.dart';
import '../models/question.dart';
import '../models/quiz.dart';

/// Colecciones:
///   categories/{id}                  -> categorías creadas por el admin
///   quizzes/{id}                     -> cuestionarios creados por el admin
///   users/{uid}  (campo role)        -> perfil; role == 'admin' = administrador
///   users/{uid}/attempts/{id}        -> historial de resultados
class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _quizzes =>
      _db.collection('quizzes');
  CollectionReference<Map<String, dynamic>> get _categories =>
      _db.collection('categories');

  Quiz _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
      Quiz.fromMap({...doc.data(), 'id': doc.id});

  // ---------- Rol ----------

  Stream<bool> isAdmin(String uid) => _db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((doc) => doc.data()?['role'] == 'admin');

  // ---------- Categorías ----------

  /// Categorías originales + las creadas por el admin.
  Stream<List<QuizCategory>> categoriesStream() {
    return _categories.snapshots().map((snap) {
      final custom =
          snap.docs.map((d) => QuizCategory.fromMap(d.id, d.data())).toList()
            ..sort(
              (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
            );
      return [...defaultCategories, ...custom];
    });
  }

  Future<void> saveCategory({
    required String name,
    required String iconKey,
    required int colorValue,
    required String uid,
  }) async {
    await _categories.add({
      'name': name.trim(),
      'icon': iconKey,
      'color': colorValue,
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Borra la categoría y también sus cuestionarios.
  Future<void> deleteCategory(String categoryId) async {
    final quizzes = await _quizzes
        .where('categoryId', isEqualTo: categoryId)
        .get();
    final batch = _db.batch();
    for (final doc in quizzes.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_categories.doc(categoryId));
    await batch.commit();
  }

  // ---------- Cuestionarios ----------

  /// Ejemplos + cuestionarios de Firestore de esa categoría.
  Stream<List<Quiz>> quizzesByCategory(String categoryId) {
    final defaults = defaultQuizzes
        .where((quiz) => quiz.categoryId == categoryId)
        .toList();
    return _quizzes
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((snap) => [...defaults, ...snap.docs.map(_fromDoc)]);
  }

  /// Todos los cuestionarios de Firestore (panel de administrador).
  Stream<List<Quiz>> allQuizzes() {
    return _quizzes.snapshots().map(
      (snap) => snap.docs.map(_fromDoc).toList()
        ..sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        ),
    );
  }

  Future<void> saveQuiz(Quiz quiz, {required String uid}) async {
    final id = _quizzes.doc().id;
    await _quizzes.doc(id).set({
      'id': id,
      'title': quiz.title,
      'categoryId': quiz.categoryId,
      'timeLimitMinutes': quiz.timeLimitMinutes,
      'createdBy': uid,
      'questions': quiz.questions.map((q) => q.toMap()).toList(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Agrega una pregunta a un cuestionario que ya existe.
  Future<void> addQuestion(String quizId, Question question) =>
      _quizzes.doc(quizId).update({
        'questions': FieldValue.arrayUnion([question.toMap()]),
      });

  Future<void> deleteQuiz(String quizId) => _quizzes.doc(quizId).delete();

  // ---------- Historial ----------

  Future<void> saveAttempt(String uid, Attempt attempt) => _db
      .collection('users')
      .doc(uid)
      .collection('attempts')
      .add(attempt.toMap());

  Stream<List<Attempt>> attempts(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('attempts')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => Attempt.fromMap(d.id, d.data())).toList(),
        );
  }
}
