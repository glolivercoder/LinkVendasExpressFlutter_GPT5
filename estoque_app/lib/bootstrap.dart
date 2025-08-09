import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'features/inventory/domain/product.dart';
import 'features/sales/domain/cart_item.dart';
import 'features/sales/domain/sale.dart';
import 'features/clients/domain/client.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env.dev');
  } catch (_) {
    // fallback silencioso se o arquivo não existir
  }
  await Hive.initFlutter();
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(CartItemAdapter());
  Hive.registerAdapter(SaleAdapter());
  Hive.registerAdapter(ClientAdapter());
  await Hive.openBox<Product>('products');
  await Hive.openBox<Sale>('sales');
  await Hive.openBox<Client>('clients');
}


