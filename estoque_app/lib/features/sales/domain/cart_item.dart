import 'package:hive/hive.dart';

part 'cart_item.g.dart';

@HiveType(typeId: 2)
class CartItem extends HiveObject {
  @HiveField(0)
  String productId;
  @HiveField(1)
  String name;
  @HiveField(2)
  double unitPrice;
  @HiveField(3)
  int quantity;

  CartItem({
    required this.productId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
  });

  double get total => unitPrice * quantity;
}


