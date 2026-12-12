import 'package:dio/dio.dart';
import '../../../../core/utils/result.dart';
import '../../domain/models/product.dart';
import '../services/product_api_service.dart';

class ProductRepository {
  final ProductApiService _apiService;

  // In-memory cache for fetched products
  List<Product>? _cachedProducts;

  ProductRepository(this._apiService);

  /// Fetches products from memory cache or remote API.
  Future<Result<List<Product>>> getProducts({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedProducts != null) {
      return Success(_cachedProducts!);
    }

    try {
      final dtos = await _apiService.fetchProducts();
      final products = dtos.map((dto) => dto.toDomain()).toList();
      _cachedProducts = products;
      return Success(products);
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

  /// Searches products by query; falls back to full product list when empty.
  Future<Result<List<Product>>> searchProducts(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return getProducts();
    }

    try {
      final dtos = await _apiService.searchProducts(trimmedQuery);
      final products = dtos.map((dto) => dto.toDomain()).toList();
      return Success(products);
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map<String, dynamic>
          ? e.response?.data['message'] as String?
          : null;
      return Failure(serverMessage ?? 'Failed to search products.');
    } catch (_) {
      return const Failure('An unexpected error occurred.');
    }
  }
}