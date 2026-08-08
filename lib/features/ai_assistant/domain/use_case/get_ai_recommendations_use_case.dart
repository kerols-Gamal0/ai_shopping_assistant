import 'package:injectable/injectable.dart';
import 'package:shopping_app/core/common/model/product_item/product_item_entity.dart';
import 'package:shopping_app/core/network/result_api.dart';
import 'package:shopping_app/features/ai_assistant/domain/entities/ai_recommendation.dart';
import 'package:shopping_app/features/ai_assistant/domain/repo/ai_assistant_repo_interface.dart';

@injectable
class GetAiRecommendationsUseCase {
  const GetAiRecommendationsUseCase(this._repo);

  final AiAssistantRepoInterface _repo;

  Future<ResultApi<List<AiRecommendation>>> invoke(String query) async {
    final result = await _repo.findProducts(query);
    switch (result) {
      case Success<List<ProductItemEntity>>(data: final products):
        final words = query
            .toLowerCase()
            .split(RegExp(r'[^a-z0-9]+'))
            .where((word) => word.length > 2)
            .toSet();
        final sorted = [...products]
          ..sort((a, b) => _score(b, words).compareTo(_score(a, words)));
        return Success(
          sorted
              .take(5)
              .map(
                (product) => AiRecommendation(
                  product: product,
                  reason: _explanation(product),
                ),
              )
              .toList(),
        );
      case Error<List<ProductItemEntity>>(messageError: final error):
        return Error(error);
    }
  }

  double _score(ProductItemEntity product, Set<String> words) {
    final searchable = [
      product.title,
      product.category,
      product.brand,
      product.description,
      ...product.tags,
    ].join(' ').toLowerCase();
    final relevance = words.where(searchable.contains).length * 4;
    return relevance + product.rating * 2 + product.discountPercentage * .08;
  }

  String _explanation(ProductItemEntity product) {
    final reasons = <String>[];
    if (product.rating >= 4) reasons.add('rated ${product.rating}/5');
    if (product.discountPercentage > 0) {
      reasons.add('${product.discountPercentage.toStringAsFixed(0)}% off');
    }
    if (product.stock > 0) reasons.add('in stock');
    if (reasons.isEmpty) reasons.add('matches your search');
    return '${product.title} is a strong match because it is ${reasons.join(', ')}.';
  }
}
