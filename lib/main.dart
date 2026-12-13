import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/database/hive_service.dart';
import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'features/cart/ui/cubit/cart_cubit.dart';
import 'features/products/ui/bloc/products_bloc.dart';
import 'features/products/ui/bloc/products_event.dart';
import 'features/products/ui/pages/products_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final hiveService = HiveService();
  await hiveService.init();

  setupDependencies(hiveService);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProductsBloc>(
          create: (_) => sl<ProductsBloc>()..add(const LoadProductsEvent()),
        ),
        BlocProvider<CartCubit>(
          create: (_) => sl<CartCubit>(),
        ),
      ],
      child: MaterialApp(
        title: 'ShopPulse',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const ProductsPage(),
      ),
    );
  }
}