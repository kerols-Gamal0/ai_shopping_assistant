import 'package:shopping_app/core/common/model/product_item/product_item_entity.dart';
import 'package:shopping_app/core/network/result_api.dart';

abstract interface class AiAssistantRepoInterface {
  Future<ResultApi<List<ProductItemEntity>>> findProducts(String query);
}
