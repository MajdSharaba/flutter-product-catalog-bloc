import 'package:dio/dio.dart';
import '../../../../core/utils/result.dart';
import '../../domain/models/product.dart';
import '../services/product_api_service.dart';
import '../services/product_local_service.dart';

class ProductRepository {
  final ProductApiService _apiService;
  final ProductLocalService _localService;

  ProductRepository(this._apiService, this._localService);

  /// Single Source of Truth: streams products directly from the local Hive box.
  Stream<List<Product>> watchProducts() => _localService.watchProducts();

  /// Returns true if local storage already contains cached products.
  bool get hasCachedProducts => _localService.hasCachedProducts;

  /// Fetches the latest products from the remote API and writes them to Hive.
  Future<Result<void>> syncProducts() async {
    try {
      final dtos = await _apiService.fetchProducts();
      final products = dtos.map((dto) => dto.toDomain()).toList();

      await _localService.cacheProducts(products);
      return const Success(null);
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map<String, dynamic>
          ? e.response?.data['message'] as String?
          : null;
      return Failure(
        serverMessage ?? 'Network error. Please check your connection.',
      );
    } catch (_) {
      return const Failure('An unexpected error occurred.');
    }
  }

  /// Searches products remotely, falling back to local Hive filtering when offline.
  Future<Result<List<Product>>> searchProducts(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return Success(_localService.getCachedProducts());
    }

    try {
      final dtos = await _apiService.searchProducts(trimmedQuery);
      final products = dtos.map((dto) => dto.toDomain()).toList();
      return Success(products);
    } on DioException catch (e) {
      final cached = _localService.getCachedProducts();
      if (cached.isNotEmpty) {
        final lowerQuery = trimmedQuery.toLowerCase();
        final filtered = cached.where((product) {
          return product.title.toLowerCase().contains(lowerQuery) ||
              product.description.toLowerCase().contains(lowerQuery) ||
              product.category.toLowerCase().contains(lowerQuery);
        }).toList();
        return Success(filtered);
      }

      final serverMessage = e.response?.data is Map<String, dynamic>
          ? e.response?.data['message'] as String?
          : null;
      return Failure(serverMessage ?? 'Failed to search products.');
    } catch (_) {
      return const Failure('An unexpected error occurred.');
    }
  }
}