import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping_app/core/constants/app_spacing.dart';
import 'package:shopping_app/core/constants/app_strings.dart';
import 'package:shopping_app/core/extensions/navigation_extension.dart';
import 'package:shopping_app/core/routing/app_routes.dart';
import 'package:shopping_app/core/di/service_locator.dart';
import 'package:shopping_app/features/ai_assistant/domain/use_case/get_ai_recommendations_use_case.dart';
import 'package:shopping_app/features/ai_assistant/presentation/view/ai_shopping_screen.dart';
import 'package:shopping_app/features/ai_assistant/presentation/view_model/ai_shopping_cubit.dart';
import 'package:shopping_app/features/cart/presentation/view_model/cart_cubit.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.allX2,
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Text(
            AppStrings.homeGreeting,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Row(
            children: [
              IconButton(
                tooltip: AppStrings.aiAssistantTitle,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MultiBlocProvider(
                      providers: [
                        BlocProvider(
                          create: (_) => AiShoppingCubit(
                            serviceLocator<GetAiRecommendationsUseCase>(),
                          ),
                        ),
                        BlocProvider.value(value: serviceLocator<CartCubit>()),
                      ],
                      child: const AiShoppingScreen(),
                    ),
                  ),
                ),
                icon: const Icon(Icons.auto_awesome),
              ),
              IconButton(
                tooltip: AppStrings.searchProductsHint,
                onPressed: () =>
                    context.pushNamed(AppRoutes.searchProductsByCategoryRoute),
                icon: const Icon(Icons.search),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
