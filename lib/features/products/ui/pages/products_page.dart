import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../cart/ui/cubit/cart_cubit.dart';
import '../../../cart/ui/widgets/cart_bottom_sheet.dart';
import '../../domain/models/product.dart';
import '../bloc/products_bloc.dart';
import '../bloc/products_event.dart';
import '../bloc/products_state.dart';
import '../widgets/category_filter_list.dart';
import '../widgets/offline_banner.dart';
import '../widgets/product_card.dart';
import '../widgets/product_search_bar.dart';
import 'product_details_page.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        actions: [
          BlocSelector<CartCubit, List<Product>, int>(
            selector: (cartItems) => cartItems.length,
            builder: (context, itemCount) {
              return Padding(
                padding: const EdgeInsets.only(right: DesignTokens.spaceMd),
                child: IconButton(
                  onPressed: () => CartBottomSheet.show(context),
                  icon: Badge(
                    isLabelVisible: itemCount > 0,
                    label: Text('$itemCount'),
                    child: const Icon(Icons.shopping_bag_outlined),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const ProductSearchBar(),
          Expanded(
            child: BlocBuilder<ProductsBloc, ProductsState>(
              builder: (context, state) {
                return switch (state) {
                  ProductsInitial() ||
                  ProductsLoading() =>
                    const _ProductsSkeletonGrid(),
                  ProductsError(:final message) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(DesignTokens.spaceXxl),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.wifi_off_rounded,
                              size: 48,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(height: DesignTokens.spaceMd),
                            Text(
                              message,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: DesignTokens.spaceLg),
                            FilledButton(
                              onPressed: () => context
                                  .read<ProductsBloc>()
                                  .add(const LoadProductsEvent()),
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ProductsLoaded(
                    :final products,
                    :final categories,
                    :final selectedCategory,
                    :final isOffline,
                  ) =>
                    Column(
                      children: [
                        if (isOffline)
                          OfflineBanner(
                            onRetry: () => context
                                .read<ProductsBloc>()
                                .add(const RefreshProductsEvent()),
                          ),
                        CategoryFilterList(
                          categories: categories,
                          selectedCategory: selectedCategory,
                        ),
                        const SizedBox(height: DesignTokens.spaceMd),
                        Expanded(
                          child: products.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No products match your search.',
                                    style: TextStyle(
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                )
                              : RefreshIndicator(
                                  onRefresh: () async {
                                    context
                                        .read<ProductsBloc>()
                                        .add(const RefreshProductsEvent());
                                  },
                                  child: GridView.builder(
                                    padding: const EdgeInsets.fromLTRB(
                                      DesignTokens.spaceLg,
                                      DesignTokens.spaceXs,
                                      DesignTokens.spaceLg,
                                      DesignTokens.spaceXl,
                                    ),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      childAspectRatio: 0.68,
                                      crossAxisSpacing: DesignTokens.spaceMd,
                                      mainAxisSpacing: DesignTokens.spaceMd,
                                    ),
                                    itemCount: products.length,
                                    itemBuilder: (context, index) {
                                      final product = products[index];
                                      return ProductCard(
                                        product: product,
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => ProductDetailsPage(
                                                product: product,
                                              ),
                                            ),
                                          );
                                        },
                                        onAddToCart: () {
                                          context
                                              .read<CartCubit>()
                                              .addToCart(product);
                                          ScaffoldMessenger.of(context)
                                            ..hideCurrentSnackBar()
                                            ..showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '${product.title} added to cart',
                                                ),
                                                duration:
                                                    const Duration(seconds: 1),
                                                behavior:
                                                    SnackBarBehavior.floating,
                                              ),
                                            );
                                        },
                                      );
                                    },
                                  ),
                                ),
                        ),
                      ],
                    ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductsSkeletonGrid extends StatelessWidget {
  const _ProductsSkeletonGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
        DesignTokens.spaceLg,
        DesignTokens.spaceXs,
        DesignTokens.spaceLg,
        DesignTokens.spaceXl,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.68,
        crossAxisSpacing: DesignTokens.spaceMd,
        mainAxisSpacing: DesignTokens.spaceMd,
      ),
      itemCount: 6,
      itemBuilder: (_, _) {
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: AppTheme.radiusLg,
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.imageBackgroundColor,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(DesignTokens.radiusLg),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(DesignTokens.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 60,
                      height: 10,
                      color: AppTheme.imageBackgroundColor,
                    ),
                    const SizedBox(height: DesignTokens.spaceSm),
                    Container(
                      width: double.infinity,
                      height: 14,
                      color: AppTheme.imageBackgroundColor,
                    ),
                    const SizedBox(height: DesignTokens.spaceXs),
                    Container(
                      width: 100,
                      height: 14,
                      color: AppTheme.imageBackgroundColor,
                    ),
                    const SizedBox(height: DesignTokens.spaceSm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 50,
                          height: 16,
                          color: AppTheme.imageBackgroundColor,
                        ),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppTheme.imageBackgroundColor,
                            borderRadius: AppTheme.radiusSm,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
