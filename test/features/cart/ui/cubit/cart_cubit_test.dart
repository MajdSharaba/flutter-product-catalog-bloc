import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_pulse/features/cart/ui/cubit/cart_cubit.dart';
import 'package:shop_pulse/features/products/domain/models/product.dart';

void main() {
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
    cartCubit = CartCubit();
  });

  tearDown(() async {
    await cartCubit.close();
  });

  group('CartCubit', () {
    test('initial state is an empty list with 0.0 totalPrice', () {
      expect(cartCubit.state, isEmpty);
      expect(cartCubit.totalPrice, 0.0);
    });

    blocTest<CartCubit, List<Product>>(
      'emits list containing added product when addToCart is called',
      build: () => cartCubit,
      act: (cubit) => cubit.addToCart(sampleProduct1),
      expect: () => [
        [sampleProduct1],
      ],
      verify: (cubit) {
        expect(cubit.totalPrice, 80.0);
      },
    );

    blocTest<CartCubit, List<Product>>(
      'calculates totalPrice accurately for multiple products and removes items',
      build: () => cartCubit,
      act: (cubit) {
        cubit.addToCart(sampleProduct1);
        cubit.addToCart(sampleProduct2);
        cubit.removeFromCart(sampleProduct1);
      },
      expect: () => [
        [sampleProduct1],
        [sampleProduct1, sampleProduct2],
        [sampleProduct2],
      ],
      verify: (cubit) {
        expect(cubit.totalPrice, 50.0);
      },
    );

    blocTest<CartCubit, List<Product>>(
      'emits empty list when clearCart is called',
      build: () => cartCubit,
      seed: () => [sampleProduct1, sampleProduct2],
      act: (cubit) => cubit.clearCart(),
      expect: () => [
        <Product>[],
      ],
      verify: (cubit) {
        expect(cubit.totalPrice, 0.0);
      },
    );
  });
}