import 'ai_recommendation.dart';

class AiMessage {
  const AiMessage({
    required this.text,
    this.isUser = false,
    this.recommendations = const [],
  });

  final String text;
  final bool isUser;
  final List<AiRecommendation> recommendations;
}
