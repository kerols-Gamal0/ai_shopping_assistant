import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/core/common/model/product_item/product_item_entity.dart';
import 'package:shopping_app/core/network/result_api.dart';
import 'package:shopping_app/features/ai_assistant/domain/repo/ai_assistant_repo_interface.dart';
import 'package:shopping_app/features/ai_assistant/domain/use_case/get_ai_recommendations_use_case.dart';

class _FakeAiAssistantRepo implements AiAssistantRepoInterface {
  @override
  Future<ResultApi<List<ProductItemEntity>>> findProducts(String query) async {
    return Success([
      ProductItemEntity(
        id: 1,
        title: 'Gaming Laptop Pro',
        category: 'laptops',
        description: 'A gaming laptop',
        rating: 4.8,
        discountPercentage: 10,
        stock: 4,
      ),
      ProductItemEntity(
        id: 2,
        title: 'Basic Laptop',
        category: 'laptops',
        description: 'An everyday laptop',
        rating: 3.5,
        stock: 2,
      ),
    ]);
  }
}

void main() {
  test('ranks products and provides an explanation', () async {
    final useCase = GetAiRecommendationsUseCase(_FakeAiAssistantRepo());

    final result = await useCase.invoke('gaming laptop');

    expect(result, isA<Success>());
    final recommendations = (result as Success).data;
    expect(recommendations.first.product.id, 1);
    expect(recommendations.first.reason, contains('rated 4.8/5'));
    expect(recommendations.first.reason, contains('in stock'));
  });
}
