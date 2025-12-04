// models/favorite.dart
import 'package:hive/hive.dart';

part 'favorite.g.dart';

@HiveType(typeId: 1) // Ubah dari 0 ke 1 untuk menghindari konflik
class Favorite extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String city;

  @HiveField(3)
  String pictureId;

  @HiveField(4)
  double rating;

  Favorite({
    required this.id,
    required this.name,
    required this.city,
    required this.pictureId,
    required this.rating,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'pictureId': pictureId,
      'rating': rating,
    };
  }

  factory Favorite.fromMap(Map<String, dynamic> map) {
    return Favorite(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      city: map['city'] ?? '',
      pictureId: map['pictureId'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
    );
  }
}
