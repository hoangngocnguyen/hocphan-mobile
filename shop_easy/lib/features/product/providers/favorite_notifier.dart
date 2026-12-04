import 'package:flutter/foundation.dart';
import 'package:shop_easy/features/product/models/product_model.dart';

class FavoriteNotifier extends ChangeNotifier {
  final List<Product> _favorites = [];

  List<Product> get favorites => List.unmodifiable(_favorites);
  int get count => _favorites.length;
  bool get isEmpty => _favorites.isEmpty;

  bool isFavorite(int productId) {
    return _favorites.any((product) => product.id == productId);
  }

  bool toggleFavorite(Product product) {
    final index = _favorites.indexWhere((item) => item.id == product.id);
    if (index >= 0) {
      _favorites.removeAt(index);
      notifyListeners();
      return false;
    }

    _favorites.add(product);
    notifyListeners();
    return true;
  }

  void removeFavorite(int productId) {
    _favorites.removeWhere((product) => product.id == productId);
    notifyListeners();
  }

  void clear() {
    _favorites.clear();
    notifyListeners();
  }
}
