import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shopping_app/features/ai_assistant/data/repo/ai_assistant_repo_impl.dart';
import 'package:shopping_app/features/ai_assistant/domain/repo/ai_assistant_repo_interface.dart';
import 'package:shopping_app/features/ai_assistant/domain/use_case/get_ai_recommendations_use_case.dart';
import 'package:shopping_app/features/search/domain/use_case/search_products_by_category_use_case.dart';

import 'service_locator.config.dart';

final GetIt serviceLocator = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<void> configureDependencies() async {
  serviceLocator.init();
  if (!serviceLocator.isRegistered<AiAssistantRepoInterface>()) {
    serviceLocator.registerLazySingleton<AiAssistantRepoInterface>(
      () => AiAssistantRepoImpl(
        serviceLocator<SearchProductsByCategoryUseCase>(),
      ),
    );
  }
  if (!serviceLocator.isRegistered<GetAiRecommendationsUseCase>()) {
    serviceLocator.registerFactory<GetAiRecommendationsUseCase>(
      () => GetAiRecommendationsUseCase(
        serviceLocator<AiAssistantRepoInterface>(),
      ),
    );
  }
}
