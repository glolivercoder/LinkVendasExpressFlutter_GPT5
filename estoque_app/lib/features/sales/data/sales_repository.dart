import 'package:hive/hive.dart';
import '../domain/sale.dart';

class SalesRepository {
  SalesRepository(this._box);
  final Box<Sale> _box;

  List<Sale> getAll() => _box.values.toList(growable: false);

  Future<void> save(Sale sale) async {
    await _box.put(sale.id, sale);
  }
}


