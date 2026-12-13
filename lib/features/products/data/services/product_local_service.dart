import '../../../../core/database/hive_service.dart';
import '../../domain/models/product.dart';
import '../mappers/product_local_mapper.dart';

/// Local persistence service acting as the Single Source of Truth for products.
class ProductLocalService {
  final HiveService _hiveService;

  ProductLocalService(this._hiveService);

  /// Emits the current cached products immediately, then emits an updated list
  Stream<List<Product>> watchProducts() async* {
    yield getCachedProducts();

    await for (final _ in _hiveService.productsBox.watch()) {
      yield getCachedProducts();
    }
  }

  /// Replaces all cached products in the Hive box with [products].
  Future<void> cacheProducts(List<Product> products) async {
    final box = _hiveService.productsBox;
    final entries = <int, Map<String, dynamic>>{
      for (final product in products)
        product.id: ProductLocalMapper.toMap(product),
    };

    await box.clear();
    await box.putAll(entries);
  }

  /// Synchronously reads all currently cached products from the Hive box.
  List<Product> getCachedProducts() {
    final box = _hiveService.productsBox;
    if (box.isEmpty) return const [];

    return box.values
        .map((raw) => ProductLocalMapper.fromMap(Map<String, dynamic>.from(raw)))
        .toList();
  }

  /// Returns true if the local cache currently holds any products.
  bool get hasCachedProducts => _hiveService.productsBox.isNotEmpty;
}