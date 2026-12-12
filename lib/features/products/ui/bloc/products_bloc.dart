import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/result.dart';
import '../../data/repositories/product_repository.dart';
import '../../domain/models/product.dart';
import 'products_event.dart';
import 'products_state.dart';

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  final ProductRepository _repository;
  List<Product> _allProducts = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';

  ProductsBloc(this._repository) : super(const ProductsInitial()) {
    on<LoadProductsEvent>(_onLoadProducts);
    on<RefreshProductsEvent>(_onRefreshProducts);
    on<SearchProductsEvent>(_onSearchProducts);
    on<SelectCategoryEvent>(_onSelectCategory);
  }

  Future<void> _onLoadProducts(
      LoadProductsEvent event,
      Emitter<ProductsState> emit,
      ) async {
    emit(const ProductsLoading());
    final result = await _repository.getProducts();
    _handleResult(result, emit);
  }

  Future<void> _onRefreshProducts(
      RefreshProductsEvent event,
      Emitter<ProductsState> emit,
      ) async {
    final result = await _repository.getProducts(forceRefresh: true);
    _handleResult(result, emit);
  }

  void _onSearchProducts(
      SearchProductsEvent event,
      Emitter<ProductsState> emit,
      ) {
    _searchQuery = event.query.trim();
    _emitFiltered(emit);
  }

  void _onSelectCategory(
      SelectCategoryEvent event,
      Emitter<ProductsState> emit,
      ) {
    _selectedCategory = event.category;
    _emitFiltered(emit);
  }

  void _handleResult(
      Result<List<Product>> result,
      Emitter<ProductsState> emit,
      ) {
    switch (result) {
      case Success(:final data):
        _allProducts = data;
        _selectedCategory = 'All';
        _searchQuery = '';
        _emitFiltered(emit);
      case Failure(:final message):
        emit(ProductsError(message));
    }
  }

  void _emitFiltered(Emitter<ProductsState> emit) {
    final categories = ['All', ..._allProducts.map((p) => p.category).toSet()];

    final filtered = _allProducts.where((product) {
      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;
      final matchesQuery = _searchQuery.isEmpty ||
          product.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();

    emit(ProductsLoaded(
      products: filtered,
      categories: categories,
      selectedCategory: _selectedCategory,
    ));
  }
}