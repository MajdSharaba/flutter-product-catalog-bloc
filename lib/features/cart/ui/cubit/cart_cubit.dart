import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../products/domain/models/product.dart';

class CartCubit extends Cubit<List<Product>> {
  CartCubit() : super([]);

  /// Adds a product to the cart.
  void addToCart(Product product) {
    emit([...state, product]);
  }

  /// Removes a single instance of a product from the cart.
  void removeFromCart(Product product) {
    final updated = List<Product>.from(state);
    updated.remove(product);
    emit(updated);
  }

  /// Clears all items from the cart.
  void clearCart() {
    emit([]);
  }

  /// Calculates the total price of all items in the cart.
  double get totalPrice =>
      state.fold(0.0, (sum, item) => sum + item.discountedPrice);
}