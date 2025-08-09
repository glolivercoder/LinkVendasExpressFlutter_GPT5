import 'package:hive/hive.dart';

part 'client.g.dart';

@HiveType(typeId: 4)
class Client extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String phone;
  @HiveField(3)
  String email;

  Client({required this.id, required this.name, this.phone = '', this.email = ''});
}


