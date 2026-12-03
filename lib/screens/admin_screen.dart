import 'package:flutter/material.dart';

import '../main.dart' show kPrimary;
import '../models/category.dart';
import '../models/question.dart';
import '../models/quiz.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// Panel del administrador: crear categorías, cuestionarios y preguntas.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this)
    ..addListener(() {
      if (!_tabs.indexIsChanging) setState(() {});
    });

  final _service = FirestoreService.instance;
  late final Stream<List<QuizCategory>> _categoriesForTab = _service
      .categoriesStream();
  late final Stream<List<QuizCategory>> _categoriesForQuizzes = _service
      .categoriesStream();
  late final Stream<List<Quiz>> _quizzes = _service.allQuizzes();

  String get _uid => AuthService.instance.currentUser?.uid ?? '';

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Ejecuta una acción de Firestore y avisa si salió bien o mal.
  Future<void> _run(Future<void> Function() action, String okMessage) async {
    try {
      await action();
      _snack(okMessage);
    } catch (e) {
      _snack('No se pudo guardar: $e\n¿Revisaste las reglas de Firestore?');
    }
  }

  Future<bool> _confirm(String title, String body) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    return ok == true;
  }

  // ---------- Acciones ----------

  Future<void> _addCategory() async {
    final data = await showDialog<_CategoryData>(
      context: context,
      builder: (_) => const _CategoryDialog(),
    );
    if (data == null) return;
    await _run(
      () => _service.saveCategory(
        name: data.name,
        iconKey: data.iconKey,
        colorValue: data.colorValue,
        uid: _uid,
      ),
      'Categoría "${data.name}" creada.',
    );
  }

  Future<void> _deleteCategory(QuizCategory category) async {
    final ok = await _confirm(
      'Eliminar categoría',
      '¿Eliminar "${category.name}" y todos sus cuestionarios?',
    );
    if (!ok) return;
    await _run(
      () => _service.deleteCategory(category.id),
      'Categoría eliminada.',
    );
  }

  Future<void> _addQuiz() async {
    List<QuizCategory> categories;
    try {
      categories = await _service.categoriesStream().first;
    } catch (_) {
      categories = defaultCategories;
    }
    if (!mounted) return;
    final quiz = await Navigator.push<Quiz>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _QuizFormPage(categories: categories),
      ),
    );
    if (quiz == null) return;
    await _run(
      () => _service.saveQuiz(quiz, uid: _uid),
      'Cuestionario "${quiz.title}" guardado.',
    );
  }

  Future<void> _addQuestion(Quiz quiz) async {
    final question = await Navigator.push<Question>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _QuestionFormPage(quizTitle: quiz.title),
      ),
    );
    if (question == null) return;
    await _run(
      () => _service.addQuestion(quiz.id, question),
      'Pregunta agregada a "${quiz.title}".',
    );
  }

  Future<void> _deleteQuiz(Quiz quiz) async {
    final ok = await _confirm(
      'Eliminar cuestionario',
      '¿Quieres eliminar "${quiz.title}"?',
    );
    if (!ok) return;
    await _run(() => _service.deleteQuiz(quiz.id), 'Cuestionario eliminado.');
  }

  Future<void> _logout() => AuthService.instance.signOut();

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final onCategories = _tabs.index == 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de administrador'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Categorías'),
            Tab(text: 'Cuestionarios'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        onPressed: onCategories ? _addCategory : _addQuiz,
        icon: const Icon(Icons.add),
        label: Text(onCategories ? 'Nueva categoría' : 'Nuevo cuestionario'),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [_buildCategoriesTab(), _buildQuizzesTab()],
      ),
    );
  }

  Widget _buildCategoriesTab() {
    return StreamBuilder<List<QuizCategory>>(
      stream: _categoriesForTab,
      builder: (context, snapshot) {
        final categories = snapshot.data ?? defaultCategories;
        if (!snapshot.hasData && !snapshot.hasError) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final c = categories[index];
            return Card(
              color: Colors.white,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: c.color.withValues(alpha: .12),
                  child: Icon(c.icon, color: c.color),
                ),
                title: Text(c.name),
                subtitle: c.isDefault ? const Text('Incluida en la app') : null,
                trailing: c.isDefault
                    ? null
                    : IconButton(
                        tooltip: 'Eliminar',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _deleteCategory(c),
                      ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildQuizzesTab() {
    return StreamBuilder<List<QuizCategory>>(
      stream: _categoriesForQuizzes,
      builder: (context, catSnap) {
        final categories = catSnap.data ?? defaultCategories;
        return StreamBuilder<List<Quiz>>(
          stream: _quizzes,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'No se pudieron cargar los cuestionarios.\n${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final quizzes = snapshot.data!;
            if (quizzes.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Aún no hay cuestionarios.\nPulsa "Nuevo cuestionario" para crear el primero.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: quizzes.length,
              itemBuilder: (context, index) {
                final quiz = quizzes[index];
                final category = categories.where(
                  (c) => c.id == quiz.categoryId,
                );
                final cat = category.isEmpty ? null : category.first;
                return Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: (cat?.color ?? kPrimary).withValues(
                        alpha: .12,
                      ),
                      child: Icon(
                        cat?.icon ?? Icons.quiz_outlined,
                        color: cat?.color ?? kPrimary,
                      ),
                    ),
                    title: Text(quiz.title),
                    subtitle: Text(
                      '${cat?.name ?? 'Sin categoría'} · '
                      '${quiz.questions.length} preguntas · '
                      '${quiz.timeLimitMinutes} min',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Agregar pregunta',
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => _addQuestion(quiz),
                        ),
                        IconButton(
                          tooltip: 'Eliminar',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _deleteQuiz(quiz),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

// =====================================================================
// Diálogo: nueva categoría
// =====================================================================

class _CategoryData {
  const _CategoryData(this.name, this.iconKey, this.colorValue);
  final String name;
  final String iconKey;
  final int colorValue;
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog();

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  String _iconKey = iconOptions.keys.first;
  int _colorValue = colorOptions.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _CategoryData(_name.text.trim(), _iconKey, _colorValue));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva categoría'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Nombre'),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Escribe un nombre'
                    : null,
              ),
              const SizedBox(height: 16),
              const Text('Ícono', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in iconOptions.entries)
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _iconKey = entry.key),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: _iconKey == entry.key
                              ? Color(_colorValue).withValues(alpha: .18)
                              : Colors.transparent,
                          border: Border.all(
                            color: _iconKey == entry.key
                                ? Color(_colorValue)
                                : Colors.black12,
                          ),
                        ),
                        child: Icon(entry.value, color: Color(_colorValue)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Color', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final value in colorOptions)
                    GestureDetector(
                      onTap: () => setState(() => _colorValue = value),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: Color(value),
                        child: _colorValue == value
                            ? const Icon(Icons.check, color: Colors.white, size: 18)
                            : null,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
          onPressed: _save,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

// =====================================================================
// Formularios de preguntas
// =====================================================================

class _QuestionDraft {
  final text = TextEditingController();
  final options = List.generate(4, (_) => TextEditingController());
  int correctOptionIndex = 0;

  Question toQuestion() => Question(
    text: text.text.trim(),
    options: options.map((o) => o.text.trim()).toList(),
    correctOptionIndex: correctOptionIndex,
  );

  void dispose() {
    text.dispose();
    for (final o in options) {
      o.dispose();
    }
  }
}

String? _required(String? value) =>
    value == null || value.trim().isEmpty ? 'Completa este campo' : null;

/// Campos de una pregunta (enunciado, 4 opciones y cuál es la correcta).
class _QuestionFields extends StatelessWidget {
  const _QuestionFields({super.key, required this.draft, required this.onChanged});
  final _QuestionDraft draft;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    const letters = ['A', 'B', 'C', 'D'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: draft.text,
          maxLines: 2,
          decoration: const InputDecoration(hintText: 'Enunciado de la pregunta'),
          validator: _required,
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < 4; i++) ...[
          TextFormField(
            controller: draft.options[i],
            decoration: InputDecoration(hintText: 'Opción ${letters[i]}'),
            validator: _required,
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 4),
        const Text(
          'Respuesta correcta',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            for (var i = 0; i < 4; i++)
              ButtonSegment(value: i, label: Text(letters[i])),
          ],
          selected: {draft.correctOptionIndex},
          onSelectionChanged: (s) {
            draft.correctOptionIndex = s.first;
            onChanged();
          },
        ),
      ],
    );
  }
}

/// Crear un cuestionario completo (título, categoría, tiempo y preguntas).
class _QuizFormPage extends StatefulWidget {
  const _QuizFormPage({required this.categories});
  final List<QuizCategory> categories;

  @override
  State<_QuizFormPage> createState() => _QuizFormPageState();
}

class _QuizFormPageState extends State<_QuizFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _minutes = TextEditingController(text: '5');
  final List<_QuestionDraft> _questions = [_QuestionDraft()];
  late String _categoryId = widget.categories.first.id;

  @override
  void dispose() {
    _title.dispose();
    _minutes.dispose();
    for (final q in _questions) {
      q.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final minutes = int.tryParse(_minutes.text.trim()) ?? 5;
    Navigator.pop(
      context,
      Quiz(
        id: '',
        title: _title.text.trim(),
        categoryId: _categoryId,
        timeLimitMinutes: minutes < 1 ? 1 : minutes,
        questions: _questions.map((q) => q.toQuestion()).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo cuestionario'),
        actions: [TextButton(onPressed: _save, child: const Text('Guardar'))],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(hintText: 'Título'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(hintText: 'Categoría'),
                items: [
                  for (final c in widget.categories)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _categoryId = v);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _minutes,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Tiempo límite (minutos)',
                  prefixIcon: Icon(Icons.timer_outlined),
                ),
                validator: (v) => int.tryParse(v?.trim() ?? '') == null
                    ? 'Escribe un número'
                    : null,
              ),
              for (var i = 0; i < _questions.length; i++) ...[
                const Divider(height: 36),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pregunta ${i + 1}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (_questions.length > 1)
                      IconButton(
                        tooltip: 'Quitar pregunta',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => setState(() {
                          _questions.removeAt(i).dispose();
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                _QuestionFields(
                  key: ObjectKey(_questions[i]),
                  draft: _questions[i],
                  onChanged: () => setState(() {}),
                ),
              ],
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => setState(() => _questions.add(_QuestionDraft())),
                icon: const Icon(Icons.add),
                label: const Text('Añadir otra pregunta'),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _save, child: const Text('Guardar cuestionario')),
            ],
          ),
        ),
      ),
    );
  }
}

/// Agregar una sola pregunta a un cuestionario existente.
class _QuestionFormPage extends StatefulWidget {
  const _QuestionFormPage({required this.quizTitle});
  final String quizTitle;

  @override
  State<_QuestionFormPage> createState() => _QuestionFormPageState();
}

class _QuestionFormPageState extends State<_QuestionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _draft = _QuestionDraft();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _draft.toQuestion());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Nueva pregunta · ${widget.quizTitle}'),
        actions: [TextButton(onPressed: _save, child: const Text('Guardar'))],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _QuestionFields(draft: _draft, onChanged: () => setState(() {})),
              const SizedBox(height: 20),
              FilledButton(onPressed: _save, child: const Text('Guardar pregunta')),
            ],
          ),
        ),
      ),
    );
  }
}
