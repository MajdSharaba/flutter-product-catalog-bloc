import 'package:dio/dio.dart';
import '../models/product_dto.dart';

class ProductApiService {
  final Dio _dio;

  ProductApiService(this._dio);

  Future<List<ProductDto>> fetchProducts() async {
    final response = await _dio.get(
      '/products',
      queryParameters: {'limit': 30},
    );
    final list = response.data['products'] as List<dynamic>;
    return list
        .map((json) => ProductDto.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProductDto>> searchProducts(String query) async {
    final response = await _dio.get(
      '/products/search',
      queryParameters: {'q': query},
    );
    final list = response.data['products'] as List<dynamic>;
    return list
        .map((json) => ProductDto.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}