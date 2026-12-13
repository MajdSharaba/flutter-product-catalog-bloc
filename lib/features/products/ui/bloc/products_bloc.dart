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
  bool _isOffline = false;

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
    // Show loading spinner only if local cache is completely empty
    if (!_repository.hasCachedProducts) {
      emit(const ProductsLoading());
    }

    // Trigger background network sync without blocking the local stream
    _syncWithRemote(emit);

    // Subscribe to Hive stream as Single Source of Truth
    await emit.forEach<List<Product>>(
      _repository.watchProducts(),
      onData: (products) {
        if (products.isEmpty) {
          return state;
        }
        _allProducts = products;
        return _buildLoadedState();
      },
    );
  }

  Future<void> _onRefreshProducts(
      RefreshProductsEvent event,
      Emitter<ProductsState> emit,
      ) async {
    await _syncWithRemote(emit);
  }

  void _onSearchProducts(
      SearchProductsEvent event,
      Emitter<ProductsState> emit,
      ) {
    _searchQuery = event.query.trim();
    if (_allProducts.isNotEmpty) {
      emit(_buildLoadedState());
    }
  }

  void _onSelectCategory(
      SelectCategoryEvent event,
      Emitter<ProductsState> emit,
      ) {
    _selectedCategory = event.category;
    if (_allProducts.isNotEmpty) {
      emit(_buildLoadedState());
    }
  }

  /// Syncs remote API data into Hive and updates offline status if network fails.
  Future<void> _syncWithRemote(Emitter<ProductsState> emit) async {
    final result = await _repository.syncProducts();
    if (emit.isDone) return;

    switch (result) {
      case Success():
        if (_isOffline) {
          _isOffline = false;
          if (_allProducts.isNotEmpty) {
            emit(_buildLoadedState());
          }
        }
      case Failure(:final message):
        _isOffline = true;
        if (_allProducts.isNotEmpty) {
          emit(_buildLoadedState());
        } else if (!_repository.hasCachedProducts) {
          emit(ProductsError(message));
        }
    }
  }

  ProductsLoaded _buildLoadedState() {
    final categories = ['All', ..._allProducts.map((p) => p.category).toSet()];

    final filtered = _allProducts.where((product) {
      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;
      final matchesQuery = _searchQuery.isEmpty ||
          product.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();

    return ProductsLoaded(
      products: filtered,
      categories: categories,
      selectedCategory: _selectedCategory,
      isOffline: _isOffline,
    );
  }
}