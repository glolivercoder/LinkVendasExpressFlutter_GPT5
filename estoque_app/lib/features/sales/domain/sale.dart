import 'package:hive/hive.dart';
import 'cart_item.dart';

part 'sale.g.dart';

@HiveType(typeId: 3)
class Sale extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  DateTime createdAt;
  @HiveField(2)
  List<CartItem> items;
  @HiveField(3)
  double discount;
  @HiveField(4)
  double paid;

  Sale({
    required this.id,
    required this.createdAt,
    required this.items,
    this.discount = 0,
    this.paid = 0,
  });

  double get subtotal => items.fold(0, (s, it) => s + it.total);
  double get total => (subtotal - discount).clamp(0, double.infinity);
}


