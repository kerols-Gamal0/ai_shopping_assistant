import 'package:injectable/injectable.dart';
import 'package:shopping_app/core/common/model/product_item/product_item_entity.dart';
import 'package:shopping_app/core/network/result_api.dart';
import 'package:shopping_app/features/ai_assistant/domain/repo/ai_assistant_repo_interface.dart';
import 'package:shopping_app/features/search/data/models/search_products_by_category_request_body.dart';
import 'package:shopping_app/features/search/domain/use_case/search_products_by_category_use_case.dart';

@LazySingleton(as: AiAssistantRepoInterface)
class AiAssistantRepoImpl implements AiAssistantRepoInterface {
  const AiAssistantRepoImpl(this._searchProducts);

  final SearchProductsByCategoryUseCase _searchProducts;

  @override
  Future<ResultApi<List<ProductItemEntity>>> findProducts(String query) async {
    ResultApi<List<ProductItemEntity>>? lastResult;
    for (final term in [query, ..._fallbackTerms(query)]) {
      final result = await _searchProducts.invoke(
        SearchProductsByCategoryRequestBody(search: term, limit: 20),
      );
      lastResult = result;
      if (result case Success<List<ProductItemEntity>>(
        data: final products,
      ) when products.isNotEmpty) {
        return result;
      }
    }
    return lastResult ?? Success(<ProductItemEntity>[]);
  }

  List<String> _fallbackTerms(String query) {
    final normalized = query.toLowerCase();
    final terms = <String>[];
    if (normalized.contains('laptop') || normalized.contains('gaming')) {
      terms.add('laptop');
    }
    if (normalized.contains('phone') || normalized.contains('smartphone')) {
      terms.add('smartphone');
    }
    if (normalized.contains('camera') || normalized.contains('photography')) {
      terms.add('camera');
    }
    if (normalized.contains('gift')) terms.add('gifts');
    return terms;
  }
}
