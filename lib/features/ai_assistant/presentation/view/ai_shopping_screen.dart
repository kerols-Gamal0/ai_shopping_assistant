import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping_app/core/common/widgets/app_btns.dart';
import 'package:shopping_app/core/constants/app_spacing.dart';
import 'package:shopping_app/core/constants/app_strings.dart';
import 'package:shopping_app/core/routing/app_routes.dart';
import 'package:shopping_app/features/ai_assistant/domain/entities/ai_message.dart';
import 'package:shopping_app/features/ai_assistant/domain/entities/ai_recommendation.dart';
import 'package:shopping_app/features/ai_assistant/presentation/view_model/ai_shopping_cubit.dart';
import 'package:shopping_app/features/cart/presentation/view_model/cart_cubit.dart';
import 'package:shopping_app/features/cart/presentation/view_model/cart_intent.dart';

class AiShoppingScreen extends StatefulWidget {
  const AiShoppingScreen({super.key});
  @override
  State<AiShoppingScreen> createState() => _AiShoppingScreenState();
}

class _AiShoppingScreenState extends State<AiShoppingScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _ask([String? suggestion]) {
    final question = suggestion ?? _controller.text;
    if (question.trim().isEmpty) return;
    context.read<AiShoppingCubit>().ask(question);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.aiAssistantTitle),
        leading: const Icon(Icons.auto_awesome),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<AiShoppingCubit, AiShoppingState>(
              builder: (context, state) {
                return ListView(
                  controller: _scrollController,
                  padding: AppSpacing.allX2,
                  children: [
                    Text(
                      AppStrings.aiAssistantSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppStrings.aiSuggestions
                          .map(
                            (suggestion) => ActionChip(
                              avatar: const Icon(
                                Icons.lightbulb_outline,
                                size: 16,
                              ),
                              label: Text(suggestion),
                              onPressed: () => _ask(suggestion),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    ...state.messages.map(
                      (message) => _MessageBubble(message: message),
                    ),
                    if (state.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    if (state.error != null)
                      Text(
                        state.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: AppSpacing.allX1,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _ask(),
                      decoration: const InputDecoration(
                        hintText: AppStrings.aiInputHint,
                        prefixIcon: Icon(Icons.chat_bubble_outline),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _ask,
                    icon: const Icon(Icons.send),
                    tooltip: 'Ask AI',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final AiMessage message;

  @override
  Widget build(BuildContext context) {
    final color = message.isUser
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.surfaceContainerHighest;
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 520),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(color: message.isUser ? Colors.white : null),
            ),
            if (message.recommendations.isNotEmpty) ...[
              const SizedBox(height: 12),
              ...message.recommendations.map(
                (recommendation) =>
                    _RecommendationCard(recommendation: recommendation),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.recommendation});
  final AiRecommendation recommendation;

  @override
  Widget build(BuildContext context) {
    final product = recommendation.product;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Image.network(
                product.thumbnail,
                width: 54,
                height: 54,
                fit: BoxFit.contain,
              ),
              title: Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                'EGP ${product.price.toStringAsFixed(2)}  •  ⭐ ${product.rating}',
              ),
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.productDetailsRoute,
                arguments: product.id,
              ),
            ),
            Text(
              recommendation.reason,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            PrimaryBtn(
              onPressed: () => context.read<CartCubit>().doIntent(
                AddToCartEvent(
                  productId: product.id.toString(),
                  title: product.title,
                  price: product.price,
                  thumbnail: product.thumbnail,
                ),
              ),
              child: const Text(AppStrings.addToCart),
            ),
          ],
        ),
      ),
    );
  }
}
