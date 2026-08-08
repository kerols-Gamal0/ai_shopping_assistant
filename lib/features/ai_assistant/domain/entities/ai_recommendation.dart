import 'package:shopping_app/core/common/model/product_item/product_item_entity.dart';

class AiRecommendation {
  const AiRecommendation({required this.product, required this.reason});

  final ProductItemEntity product;
  final String reason;
}
