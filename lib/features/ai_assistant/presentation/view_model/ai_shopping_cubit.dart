import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping_app/core/network/result_api.dart';
import 'package:shopping_app/features/ai_assistant/domain/entities/ai_message.dart';
import 'package:shopping_app/features/ai_assistant/domain/use_case/get_ai_recommendations_use_case.dart';

class AiShoppingState {
  const AiShoppingState({
    this.messages = const [
      AiMessage(
        text:
            'Hi! I can help you find the right product. Tell me what you need, your budget, or who you are shopping for.',
      ),
    ],
    this.isLoading = false,
    this.error,
  });

  final List<AiMessage> messages;
  final bool isLoading;
  final String? error;

  AiShoppingState copyWith({
    List<AiMessage>? messages,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return AiShoppingState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class AiShoppingCubit extends Cubit<AiShoppingState> {
  AiShoppingCubit(this._getRecommendations) : super(const AiShoppingState());

  final GetAiRecommendationsUseCase _getRecommendations;

  Future<void> ask(String question) async {
    final query = question.trim();
    if (query.isEmpty || state.isLoading) return;

    final messages = [...state.messages, AiMessage(text: query, isUser: true)];
    emit(state.copyWith(messages: messages, isLoading: true, clearError: true));

    final result = await _getRecommendations.invoke(query);
    switch (result) {
      case Success(data: final recommendations):
        emit(
          state.copyWith(
            messages: [
              ...messages,
              AiMessage(
                text: recommendations.isEmpty
                    ? 'I could not find a close match. Try adding a product type, budget, or use case.'
                    : 'Here are my best matches. I considered relevance, rating, discount, and availability.',
                recommendations: recommendations,
              ),
            ],
            isLoading: false,
          ),
        );
      case Error(messageError: final error):
        emit(state.copyWith(isLoading: false, error: error));
    }
  }
}
