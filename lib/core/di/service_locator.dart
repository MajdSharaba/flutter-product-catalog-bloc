import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import '../../features/cart/data/cart_local_service.dart';
import '../../features/cart/ui/cubit/cart_cubit.dart';
import '../../features/products/data/repositories/product_repository.dart';
import '../../features/products/data/services/product_api_service.dart';
import '../../features/products/data/services/product_local_service.dart';
import '../../features/products/ui/bloc/products_bloc.dart';
import '../database/hive_service.dart';

final sl = GetIt.instance;

void setupDependencies(HiveService hiveService) {
  // 1. Core - Database & Network Client
  sl.registerSingleton<HiveService>(hiveService);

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
  sl.registerLazySingleton<ProductLocalService>(
        () => ProductLocalService(sl<HiveService>()),
  );
  sl.registerLazySingleton<CartLocalService>(
        () => CartLocalService(sl<HiveService>()),
  );

  // 3. Repositories
  sl.registerLazySingleton<ProductRepository>(
        () => ProductRepository(
      sl<ProductApiService>(),
      sl<ProductLocalService>(),
    ),
  );

  // 4. BLoCs & Cubits
  sl.registerFactory<ProductsBloc>(
        () => ProductsBloc(sl<ProductRepository>()),
  );

  sl.registerLazySingleton<CartCubit>(
        () => CartCubit(sl<CartLocalService>()),
  );
}