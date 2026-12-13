import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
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
          BlocBuilder<CartCubit, List<Product>>(
            builder: (context, cartItems) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: IconButton(
                  onPressed: () => CartBottomSheet.show(context),
                  icon: Badge(
                    isLabelVisible: cartItems.isNotEmpty,
                    label: Text('${cartItems.length}'),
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
                  ProductsInitial() || ProductsLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  ProductsError(:final message) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            size: 48,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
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
                          const SizedBox(height: 12),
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
                                  16,
                                  4,
                                  16,
                                  20,
                                ),
                                gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.68,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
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
                                          .showSnackBar(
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