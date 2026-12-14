import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_pulse/features/cart/data/cart_local_service.dart';
import 'package:shop_pulse/features/cart/ui/cubit/cart_cubit.dart';
import 'package:shop_pulse/features/products/domain/models/product.dart';

class MockCartLocalService extends Mock implements CartLocalService {}

void main() {
  late MockCartLocalService mockLocalService;
  late CartCubit cartCubit;

  const sampleProduct1 = Product(
    id: 1,
    title: 'Wireless Headphones',
    description: 'Noise cancelling',
    category: 'electronics',
    price: 100.0,
    discountPercentage: 20.0, // discountedPrice = 80.0
    rating: 4.5,
    stock: 10,
    thumbnail: 'https://example.com/1.png',
  );

  const sampleProduct2 = Product(
    id: 2,
    title: 'Smart Watch',
    description: 'Fitness tracker',
    category: 'electronics',
    price: 50.0,
    discountPercentage: 0.0, // discountedPrice = 50.0
    rating: 4.8,
    stock: 5,
    thumbnail: 'https://example.com/2.png',
  );

  setUp(() {
    mockLocalService = MockCartLocalService();
    when(() => mockLocalService.getCartItems()).thenReturn([]);
    when(() => mockLocalService.saveCartItems(any())).thenAnswer((_) async {});
    when(() => mockLocalService.clearCart()).thenAnswer((_) async {});

    cartCubit = CartCubit(mockLocalService);
  });

  tearDown(() async {
    await cartCubit.close();
  });

  group('CartCubit', () {
    test('initial state loads persisted items from local service', () {
      expect(cartCubit.state, isEmpty);
      expect(cartCubit.totalPrice, 0.0);
      verify(() => mockLocalService.getCartItems()).called(1);
    });

    test('loads pre-existing cart items from local service on initialization', () {
      when(() => mockLocalService.getCartItems())
          .thenReturn([sampleProduct1, sampleProduct2]);

      final preloadedCubit = CartCubit(mockLocalService);

      expect(preloadedCubit.state, [sampleProduct1, sampleProduct2]);
      expect(preloadedCubit.totalPrice, 130.0);

      preloadedCubit.close();
    });

    blocTest<CartCubit, List<Product>>(
      'emits list containing added product and saves to local service when addToCart is called',
      build: () => cartCubit,
      act: (cubit) async => cubit.addToCart(sampleProduct1),
      expect: () => [
        [sampleProduct1],
      ],
      verify: (cubit) {
        expect(cubit.totalPrice, 80.0);
        verify(() => mockLocalService.saveCartItems([sampleProduct1])).called(1);
      },
    );

    blocTest<CartCubit, List<Product>>(
      'calculates totalPrice accurately for multiple products, removes items, and persists updates',
      build: () => cartCubit,
      act: (cubit) async {
        await cubit.addToCart(sampleProduct1);
        await cubit.addToCart(sampleProduct2);
        await cubit.removeFromCart(sampleProduct1);
      },
      expect: () => [
        [sampleProduct1],
        [sampleProduct1, sampleProduct2],
        [sampleProduct2],
      ],
      verify: (cubit) {
        expect(cubit.totalPrice, 50.0);
        verify(() => mockLocalService.saveCartItems([sampleProduct1])).called(1);
        verify(() => mockLocalService.saveCartItems([sampleProduct1, sampleProduct2])).called(1);
        verify(() => mockLocalService.saveCartItems([sampleProduct2])).called(1);
      },
    );

    blocTest<CartCubit, List<Product>>(
      'emits empty list and clears local storage when clearCart is called',
      build: () => cartCubit,
      seed: () => [sampleProduct1, sampleProduct2],
      act: (cubit) async => cubit.clearCart(),
      expect: () => [
        <Product>[],
      ],
      verify: (cubit) {
        expect(cubit.totalPrice, 0.0);
        verify(() => mockLocalService.clearCart()).called(1);
      },
    );
  });
}