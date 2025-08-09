import 'package:hive/hive.dart';

part 'product.g.dart';

@HiveType(typeId: 1)
class Product extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String sku;
  @HiveField(3)
  int stock;
  @HiveField(4)
  double price;

  Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.stock,
    required this.price,
  });

  Product copyWith({String? name, String? sku, int? stock, double? price}) {
    return Product(
      id: id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      stock: stock ?? this.stock,
      price: price ?? this.price,
    );
  }
}


