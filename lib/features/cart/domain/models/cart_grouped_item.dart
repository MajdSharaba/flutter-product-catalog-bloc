import '../../../products/domain/models/product.dart';

class CartGroupedItem {
  final Product product;
  final int quantity;

  const CartGroupedItem({
    required this.product,
    required this.quantity,
  });

  double get lineTotal => product.discountedPrice * quantity;
}
