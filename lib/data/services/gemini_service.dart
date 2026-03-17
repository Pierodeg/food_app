import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:food_app/data/services/nutrition_calculator.dart';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';
import '../models/recipe_step.dart';
import 'dart:convert';

class GeminiService {
  late final String _apiKey;

  GeminiService() {
    _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    if (_apiKey.isEmpty) {
      throw Exception('GEMINI_API_KEY non trovata nel .env');
    }
  }

  Future<Recipe> generateRecipe({
    required List<String> ingredients,
    List<String> preferences = const [],
  }) async {
    final ingredientsList = ingredients.join(', ');
    final preferencesList =
        preferences.isEmpty ? '' : 'Preferenze: ${preferences.join(', ')}.';

    final prompt = '''
Sei uno chef italiano esperto. Crea una ricetta italiana usando SOLO questi ingredienti disponibili: $ingredientsList.
$preferencesList

Rispondi SOLO con un oggetto JSON valido, senza markdown, senza backtick, senza testo aggiuntivo.
Il JSON deve avere esattamente questa struttura:
{
  "name": "Nome della ricetta",
  "description": "Descrizione breve e appetitosa",
  "prepTime": 30,
  "servings": 2,
  "ingredients": [
    {"foodName": "nome ingrediente", "quantity": 100, "unit": "g"}
  ],
  "steps": [
    {"name": "Nome fase", "description": "Descrizione dettagliata", "durationMinutes": 10, "type": "preparation", "order": 0}
  ],
  "tags": ["tag1", "tag2"]
}

Regole:
- type deve essere uno tra: "preparation", "cooking", "rest"
- Usa solo ingredienti dalla lista fornita
- Le quantità devono essere realistiche
- Minimo 3 step, massimo 8
- Minimo 2 tag (es. "Veloce", "Italiano", "Vegetariano", "Proteico")
- prepTime in minuti totali
''';

    try {
      final response = await http.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=$_apiKey',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt},
              ],
            },
          ],
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Errore API Gemini: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      String text = data['candidates'][0]['content']['parts'][0]['text'];

      String cleaned = text.trim();
      if (cleaned.startsWith('```')) {
        cleaned = cleaned.replaceAll(RegExp(r'```json|```'), '').trim();
      }

      final Map<String, dynamic> json = jsonDecode(cleaned);
      return _parseRecipe(json);
    } catch (e) {
      rethrow;
    }
  }

  Recipe _parseRecipe(Map<String, dynamic> json) {
    final ingredients =
        (json['ingredients'] as List)
            .map(
              (i) => RecipeIngredient(
                foodName: i['foodName'] ?? '',
                quantity: (i['quantity'] ?? 0).toDouble(),
                unit: i['unit'] ?? 'g',
              ),
            )
            .toList();

    final steps =
        (json['steps'] as List).asMap().entries.map((e) {
          final s = e.value;
          return RecipeStep(
            id: 'step_${e.key}',
            name: s['name'] ?? '',
            description: s['description'] ?? '',
            durationMinutes: (s['durationMinutes'] ?? 0),
            type: _parseStepType(s['type'] ?? 'preparation'),
            order: e.key,
          );
        }).toList();

    return Recipe(
      id: '',
      name: json['name'] ?? 'Ricetta AI',
      description: json['description'] ?? '',
      prepTime: (json['prepTime'] ?? 0),
      servings: (json['servings'] ?? 2),
      ingredients: ingredients,
      steps: steps,
      totalNutrients: NutritionCalculator.calculate(ingredients), // ← qui
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.now(),
    );
  }

  StepType _parseStepType(String type) {
    switch (type) {
      case 'cooking':
        return StepType.cooking;
      case 'rest':
        return StepType.rest;
      default:
        return StepType.preparation;
    }
  }
}
