import 'package:equatable/equatable.dart';

sealed class ProductsEvent extends Equatable {
  const ProductsEvent();

  @override
  List<Object> get props => [];
}

final class LoadProductsEvent extends ProductsEvent {
  const LoadProductsEvent();
}

final class RefreshProductsEvent extends ProductsEvent {
  const RefreshProductsEvent();
}

final class SearchProductsEvent extends ProductsEvent {
  final String query;

  const SearchProductsEvent(this.query);

  @override
  List<Object> get props => [query];
}

final class SelectCategoryEvent extends ProductsEvent {
  final String category;

  const SelectCategoryEvent(this.category);

  @override
  List<Object> get props => [category];
}