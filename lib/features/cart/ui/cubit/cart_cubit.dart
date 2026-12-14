import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../products/domain/models/product.dart';
import '../../data/cart_local_service.dart';

class CartCubit extends Cubit<List<Product>> {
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
}