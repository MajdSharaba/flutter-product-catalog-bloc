import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../products/domain/models/product.dart';
import '../cubit/cart_cubit.dart';
import 'cart_item_tile.dart';
import 'empty_cart_view.dart';
import 'free_shipping_bar.dart';

class CartBottomSheet extends StatelessWidget {
  const CartBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppTheme.sheetTopRadius,
      ),
      builder: (_) => const CartBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, List<Product>>(
      builder: (context, cartItems) {
        final cartCubit = context.read<CartCubit>();
        final totalPrice = cartCubit.totalPrice;
        final groupedItems = cartCubit.groupedItems;

        return Padding(
          padding: EdgeInsets.fromLTRB(
            DesignTokens.spaceXl,
            DesignTokens.spaceLg,
            DesignTokens.spaceXl,
            DesignTokens.spaceXxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: DesignTokens.spaceXs,
                  decoration: BoxDecoration(
                    color: AppTheme.dividerColor,
                    borderRadius: AppTheme.radiusSm,
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.spaceLg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Shopping Cart (${cartItems.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryColor,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (cartItems.isNotEmpty)
                    TextButton(
                      onPressed: () => cartCubit.clearCart(),
                      child: const Text('Clear All'),
                    ),
                ],
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              if (cartItems.isEmpty)
                const EmptyCartView()
              else ...[
                const FreeShippingBar(),
                const SizedBox(height: DesignTokens.spaceMd),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: groupedItems.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: DesignTokens.spaceLg),
                    itemBuilder: (context, index) {
                      return CartItemTile(item: groupedItems[index]);
                    },
                  ),
                ),
                const Divider(height: DesignTokens.spaceXxl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      '\$${totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryColor,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DesignTokens.spaceLg),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      cartCubit.clearCart();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('Order placed successfully!'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(
                        vertical: DesignTokens.spaceLg,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppTheme.radiusMd,
                      ),
                    ),
                    child: const Text(
                      'Checkout',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
