import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../products/domain/models/product.dart';
import '../../data/cart_local_service.dart';
import '../../domain/models/cart_grouped_item.dart';

class CartCubit extends Cubit<List<Product>> {
  static const double freeShippingThreshold = 50.0;
  final CartLocalService _localService;

  CartCubit(this._localService) : super(_localService.getCartItems());

  /// Adds a product to the cart and persists the updated list.
  Future<void> addToCart(Product product) async {
    final updated = [...state, product];
    emit(updated);
    await _localService.saveCartItems(updated);
  }

  /// Removes a single instance of a product from the cart and persists the change.
  Future<void> removeFromCart(Product product) async {
    final updated = List<Product>.from(state);
    updated.remove(product);
    emit(updated);
    await _localService.saveCartItems(updated);
  }

  /// Clears all items from the cart and clears persisted storage.
  Future<void> clearCart() async {
    emit([]);
    await _localService.clearCart();
  }

  /// Calculates the total price of all items in the cart.
  double get totalPrice =>
      state.fold(0.0, (sum, item) => sum + item.discountedPrice);

  /// Aggregates duplicate items into grouped rows with quantities and line totals.
  List<CartGroupedItem> get groupedItems {
    final Map<int, CartGroupedItem> grouped = {};
    for (final item in state) {
      final existing = grouped[item.id];
      if (existing != null) {
        grouped[item.id] = CartGroupedItem(
          product: item,
          quantity: existing.quantity + 1,
        );
      } else {
        grouped[item.id] = CartGroupedItem(product: item, quantity: 1);
      }
    }
    return grouped.values.toList();
  }

  /// Remaining amount needed to reach free shipping.
  double get remainingForFreeShipping =>
      (freeShippingThreshold - totalPrice).clamp(0.0, freeShippingThreshold);

  /// Normalized progress (0.0 to 1.0) towards free shipping.
  double get freeShippingProgress =>
      (totalPrice / freeShippingThreshold).clamp(0.0, 1.0);

  /// Whether the cart total qualifies for free shipping.
  bool get isFreeShippingUnlocked => totalPrice >= freeShippingThreshold;
}
