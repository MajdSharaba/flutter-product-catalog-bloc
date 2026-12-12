import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import '../../features/cart/ui/cubit/cart_cubit.dart';
import '../../features/products/data/repositories/product_repository.dart';
import '../../features/products/data/services/product_api_service.dart';
import '../../features/products/ui/bloc/products_bloc.dart';

final sl = GetIt.instance;

void setupDependencies() {
  // 1. Core - Network Client
  sl.registerLazySingleton<Dio>(
        () => Dio(
      BaseOptions(
        baseUrl: 'https://dummyjson.com',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    ),
  );

  // 2. Services
  sl.registerLazySingleton<ProductApiService>(
        () => ProductApiService(sl<Dio>()),
  );

  // 3. Repositories
  sl.registerLazySingleton<ProductRepository>(
        () => ProductRepository(sl<ProductApiService>()),
  );

  // 4. BLoCs & Cubits
  sl.registerFactory<ProductsBloc>(
        () => ProductsBloc(sl<ProductRepository>()),
  );

  sl.registerLazySingleton<CartCubit>(
        () => CartCubit(),
  );
}