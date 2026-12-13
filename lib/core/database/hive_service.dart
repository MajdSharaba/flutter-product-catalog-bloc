import 'package:hive_ce_flutter/hive_flutter.dart';

class HiveService {
  static const String productsBoxName = 'products_box';
  static const String cartBoxName = 'cart_box';

  /// Initializes Hive and opens required boxes in parallel at app startup.
  Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(productsBoxName),
      Hive.openBox(cartBoxName),
    ]);
  }

  /// Box for caching product catalog items for offline access.
  Box get productsBox => Hive.box(productsBoxName);

  /// Box for persisting shopping cart items across app sessions.
  Box get cartBox => Hive.box(cartBoxName);
}