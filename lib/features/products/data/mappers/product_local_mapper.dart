import '../../domain/models/product.dart';

/// Converts [Product] domain models to [Map] for Hive storage and vice versa.
class ProductLocalMapper {
  // Private constructor to prevent instantiation; all methods are static.
  const ProductLocalMapper._();

  /// Converts a [Product] object into a [Map] to be saved in Hive.
  static Map<String, dynamic> toMap(Product product) {
    return {
      'id': product.id,
      'title': product.title,
      'description': product.description,
      'category': product.category,
      'price': product.price,
      'discountPercentage': product.discountPercentage,
      'rating': product.rating,
      'stock': product.stock,
      'thumbnail': product.thumbnail,
      'images': product.images,
    };
  }

  /// Reconstructs a [Product] object from a [Map] retrieved from Hive.
  static Product fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int,
      title: map['title'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      price: (map['price'] as num).toDouble(),
      discountPercentage: (map['discountPercentage'] as num).toDouble(),
      rating: (map['rating'] as num).toDouble(),
      stock: map['stock'] as int,
      thumbnail: map['thumbnail'] as String,
      images: List<String>.from(map['images'] as List? ?? const []),
    );
  }
}