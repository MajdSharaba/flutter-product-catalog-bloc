import 'package:equatable/equatable.dart';
import '../../domain/models/product.dart';

sealed class ProductsState extends Equatable {
  const ProductsState();

  @override
  List<Object> get props => [];
}

final class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

final class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

final class ProductsLoaded extends ProductsState {
  final List<Product> products;
  final List<String> categories;
  final String selectedCategory;
  final bool isOffline;

  const ProductsLoaded({
    required this.products,
    required this.categories,
    this.selectedCategory = 'All',
    this.isOffline = false,
  });

  @override
  List<Object> get props => [products, categories, selectedCategory, isOffline];
}

final class ProductsError extends ProductsState {
  final String message;

  const ProductsError(this.message);

  @override
  List<Object> get props => [message];
}