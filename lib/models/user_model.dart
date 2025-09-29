import 'package:hive/hive.dart';

part 'user_model.g.dart'; // This will be generated

@HiveType(typeId: 0) // Unique ID for the Hive type
class UserModel {
  @HiveField(0)
  final String uid;
  @HiveField(1)
  final String email;
  @HiveField(2)
  final String displayName;

  UserModel({required this.uid, required this.email, this.displayName = ''});
}
