import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_pulse/core/utils/result.dart';
import 'package:shop_pulse/features/products/data/repositories/product_repository.dart';
import 'package:shop_pulse/features/products/domain/models/product.dart';
import 'package:shop_pulse/features/products/ui/bloc/products_bloc.dart';
import 'package:shop_pulse/features/products/ui/bloc/products_event.dart';
import 'package:shop_pulse/features/products/ui/bloc/products_state.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository mockRepository;
  late ProductsBloc productsBloc;

  const mockProducts = [
    Product(
      id: 1,
      title: 'iPhone 16 Pro',
      description: 'Apple flagship smartphone',
      category: 'smartphones',
      price: 1200.0,
      discountPercentage: 10.0,
      rating: 4.9,
      stock: 15,
      thumbnail: 'https://example.com/iphone.png',
    ),
    Product(
      id: 2,
      title: 'MacBook Air M3',
      description: 'Lightweight laptop',
      category: 'laptops',
      price: 1500.0,
      discountPercentage: 5.0,
      rating: 4.8,
      stock: 8,
      thumbnail: 'https://example.com/macbook.png',
    ),
  ];

  setUp(() {
    mockRepository = MockProductRepository();
    productsBloc = ProductsBloc(mockRepository);
  });

  tearDown(() async {
    await productsBloc.close();
  });

  group('ProductsBloc', () {
    test('initial state is ProductsInitial', () {
      expect(productsBloc.state, const ProductsInitial());
    });

    blocTest<ProductsBloc, ProductsState>(
      'emits [ProductsLoading, ProductsLoaded] when LoadProductsEvent succeeds',
      build: () {
        when(() => mockRepository.getProducts())
            .thenAnswer((_) async => const Success(mockProducts));
        return productsBloc;
      },
      act: (bloc) => bloc.add(const LoadProductsEvent()),
      expect: () => [
        const ProductsLoading(),
        const ProductsLoaded(
          products: mockProducts,
          categories: ['All', 'smartphones', 'laptops'],
          selectedCategory: 'All',
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.getProducts()).called(1);
      },
    );

    blocTest<ProductsBloc, ProductsState>(
      'emits [ProductsLoading, ProductsError] when LoadProductsEvent fails',
      build: () {
        when(() => mockRepository.getProducts())
            .thenAnswer((_) async => const Failure('Network error'));
        return productsBloc;
      },
      act: (bloc) => bloc.add(const LoadProductsEvent()),
      expect: () => [
        const ProductsLoading(),
        const ProductsError('Network error'),
      ],
    );

    blocTest<ProductsBloc, ProductsState>(
      'filters products by category when SelectCategoryEvent is added',
      build: () {
        when(() => mockRepository.getProducts())
            .thenAnswer((_) async => const Success(mockProducts));
        return productsBloc;
      },
      act: (bloc) async {
        bloc.add(const LoadProductsEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SelectCategoryEvent('laptops'));
      },
      expect: () => [
        const ProductsLoading(),
        const ProductsLoaded(
          products: mockProducts,
          categories: ['All', 'smartphones', 'laptops'],
          selectedCategory: 'All',
        ),
        ProductsLoaded(
          products: [mockProducts[1]],
          categories: const ['All', 'smartphones', 'laptops'],
          selectedCategory: 'laptops',
        ),
      ],
    );

    blocTest<ProductsBloc, ProductsState>(
      'filters products by search query when SearchProductsEvent is added',
      build: () {
        when(() => mockRepository.getProducts())
            .thenAnswer((_) async => const Success(mockProducts));
        return productsBloc;
      },
      act: (bloc) async {
        bloc.add(const LoadProductsEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SearchProductsEvent('iphone'));
      },
      expect: () => [
        const ProductsLoading(),
        const ProductsLoaded(
          products: mockProducts,
          categories: ['All', 'smartphones', 'laptops'],
          selectedCategory: 'All',
        ),
        ProductsLoaded(
          products: [mockProducts[0]],
          categories: const ['All', 'smartphones', 'laptops'],
          selectedCategory: 'All',
        ),
      ],
    );
  });
}