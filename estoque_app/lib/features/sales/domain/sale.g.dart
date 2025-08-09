part of 'sale.dart';

class SaleAdapter extends TypeAdapter<Sale> {
  @override
  final int typeId = 3;

  @override
  Sale read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Sale(
      id: fields[0] as String,
      createdAt: fields[1] as DateTime,
      items: (fields[2] as List).cast<CartItem>(),
      discount: (fields[3] as num).toDouble(),
      paid: (fields[4] as num).toDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, Sale obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.createdAt)
      ..writeByte(2)
      ..write(obj.items)
      ..writeByte(3)
      ..write(obj.discount)
      ..writeByte(4)
      ..write(obj.paid);
  }
}


