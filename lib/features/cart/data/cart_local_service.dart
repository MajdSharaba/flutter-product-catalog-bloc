import 'package:hive_ce_flutter/hive_flutter.dart';
import '../../../../core/database/hive_service.dart';
import '../../products/data/mappers/product_local_mapper.dart';
import '../../products/domain/models/product.dart';


/// Persists and retrieves shopping cart items in Hive as the local storage layer.
class CartLocalService {
  final HiveService _hiveService;

  CartLocalService(this._hiveService);

  Box get _box => _hiveService.cartBox;

  /// Loads persisted cart items from Hive in their stored order.
  List<Product> getCartItems() {
    return _box.values.map((rawItem) {
      final map = Map<String, dynamic>.from(rawItem as Map);
      return ProductLocalMapper.fromMap(map);
    }).toList();
  }

  /// Persists the full updated list of cart items in Hive.
  Future<void> saveCartItems(List<Product> items) async {
    await _box.clear();
    final mappedItems = items.map(ProductLocalMapper.toMap).toList();
    if (mappedItems.isNotEmpty) {
      await _box.addAll(mappedItems);
    }
  }

  /// Clears all stored cart items from Hive.
  Future<void> clearCart() async {
    await _box.clear();
  }
}