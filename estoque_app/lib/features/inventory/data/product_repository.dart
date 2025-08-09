import 'package:hive/hive.dart';
import '../domain/product.dart';

class ProductRepository {
  ProductRepository(this._box);

  final Box<Product> _box;

  List<Product> getAll() => _box.values.toList(growable: false);

  Future<void> put(Product product) async {
    await _box.put(product.id, product);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> incrementStock(String id, int delta) async {
    final item = _box.get(id);
    if (item == null) return;
    final updated = item.copyWith(stock: (item.stock + delta).clamp(0, 1 << 31));
    await _box.put(id, updated);
  }
}


