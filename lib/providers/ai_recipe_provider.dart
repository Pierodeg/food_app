import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/recipe.dart';
import '../data/services/gemini_service.dart';

final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService();
});

// Stato generazione ricetta
enum AiRecipeStatus { idle, loading, success, error }

class AiRecipeState {
  final AiRecipeStatus status;
  final Recipe? recipe;
  final String? error;

  const AiRecipeState({
    this.status = AiRecipeStatus.idle,
    this.recipe,
    this.error,
  });

  AiRecipeState copyWith({
    AiRecipeStatus? status,
    Recipe? recipe,
    String? error,
  }) {
    return AiRecipeState(
      status: status ?? this.status,
      recipe: recipe ?? this.recipe,
      error: error ?? this.error,
    );
  }
}

class AiRecipeNotifier extends StateNotifier<AiRecipeState> {
  final GeminiService _gemini;

  AiRecipeNotifier(this._gemini) : super(const AiRecipeState());

  Future<void> generate({
    required List<String> ingredients,
    List<String> preferences = const [],
  }) async {
    state = state.copyWith(status: AiRecipeStatus.loading);
    try {
      final recipe = await _gemini.generateRecipe(
        ingredients: ingredients,
        preferences: preferences,
      );
      state = state.copyWith(
        status: AiRecipeStatus.success,
        recipe: recipe,
      );
    } catch (e) {
      state = state.copyWith(
        status: AiRecipeStatus.error,
        error: e.toString(),
      );
    }
  }

  void reset() {
    state = const AiRecipeState();
  }
}

final aiRecipeProvider =
    StateNotifierProvider<AiRecipeNotifier, AiRecipeState>((ref) {
  return AiRecipeNotifier(ref.watch(geminiServiceProvider));
});