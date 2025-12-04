// controller/favorite.dart
import 'package:hive/hive.dart';
import '../../models/favorite.dart';

class FavouriteController {
  final Box<Favorite> favoriteBox = Hive.box<Favorite>('Favorites');

  Future<bool> isFavourite(String id) async {
    return favoriteBox.values.any((item) => item.id == id);
  }

  Future<void> addToFavourite(Favorite favorite) async {
    if (!await isFavourite(favorite.id)) {
      await favoriteBox.add(favorite);
    }
  }

  Future<void> removeFromFavourite(String id) async {
    final key = favoriteBox.keys.firstWhere(
      (k) => favoriteBox.get(k)?.id == id,
      orElse: () => null,
    );

    if (key != null) {
      await favoriteBox.delete(key);
    }
  }

  Future<List<Map<String, dynamic>>> getAllFavourites() async {
    return favoriteBox.values.map((fav) => fav.toMap()).toList();
  }

  Future<List<Favorite>> getAllFavouritesObject() async {
    return favoriteBox.values.toList();
  }

  Future<void> clearAllFavourites() async {
    await favoriteBox.clear();
  }

  int getFavouriteCount() {
    return favoriteBox.length;
  }
}
