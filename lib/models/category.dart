import 'package:flutter/material.dart';

import '../data/default_data.dart';

/// Íconos que el administrador puede elegir para una categoría.
const Map<String, IconData> iconOptions = {
  'public': Icons.public_rounded,
  'pets': Icons.pets_rounded,
  'idea': Icons.lightbulb_outline_rounded,
  'sports': Icons.sports_soccer_rounded,
  'park': Icons.park_rounded,
  'eco': Icons.eco_rounded,
  'music': Icons.music_note_rounded,
  'movie': Icons.movie_rounded,
  'book': Icons.menu_book_rounded,
  'science': Icons.science_rounded,
  'history': Icons.account_balance_rounded,
  'food': Icons.restaurant_rounded,
  'tech': Icons.computer_rounded,
  'art': Icons.palette_rounded,
};

/// Colores que el administrador puede elegir.
const List<int> colorOptions = [
  0xFF2878D0,
  0xFF43A047,
  0xFFF28C28,
  0xFFE34B4B,
  0xFF00897B,
  0xFF8E44AD,
  0xFFD81B60,
  0xFF5D4037,
];

class QuizCategory {
  const QuizCategory({
    required this.id,
    required this.name,
    this.iconKey = 'idea',
    this.colorValue = 0xFF613CC6,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final String iconKey;
  final int colorValue;

  /// true = categoría incluida en la app (no se puede borrar).
  final bool isDefault;

  Color get color => Color(colorValue);
  IconData get icon => iconOptions[iconKey] ?? Icons.quiz_outlined;

  factory QuizCategory.fromMap(String id, Map<String, dynamic> map) =>
      QuizCategory(
        id: id,
        name: map['name'] as String? ?? '',
        iconKey: map['icon'] as String? ?? 'idea',
        colorValue: (map['color'] as num?)?.toInt() ?? 0xFF613CC6,
      );
}

const _defaultIconKeys = ['public', 'pets', 'idea', 'sports', 'park', 'eco'];

/// Las 6 categorías originales (salen de `categories` en default_data.dart).
final List<QuizCategory> defaultCategories = List.generate(
  categories.length,
  (i) => QuizCategory(
    id: categories[i]['id']!,
    name: categories[i]['name']!,
    iconKey: i < _defaultIconKeys.length ? _defaultIconKeys[i] : 'idea',
    colorValue: colorOptions[i % colorOptions.length],
    isDefault: true,
  ),
);
