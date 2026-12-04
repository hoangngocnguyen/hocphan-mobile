import 'package:flutter/foundation.dart';
import 'package:shop_easy/core/network/api_error.dart';
import 'package:shop_easy/features/cart/models/cart_item_model.dart';
import 'package:shop_easy/features/cart/services/cart_service.dart';
import 'package:shop_easy/features/product/models/product_model.dart';

class CartNotifier extends ChangeNotifier {
  final CartService _service;

  List<CartItem> _items = [];
  bool _isLoading = false;
  String? _error;
  int? _loadedUserId;

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _items.isEmpty;

  int get totalQuantity =>
      _items.fold<int>(0, (sum, item) => sum + item.quantity);

  int get itemCount => totalQuantity;

  double get subtotal =>
      _items.fold<double>(0, (sum, item) => sum + item.lineTotal);

  double get discountedSubtotal =>
      _items.fold<double>(0, (sum, item) => sum + item.discountedLineTotal);

  CartNotifier({CartService? service}) : _service = service ?? CartService();

  Future<void> loadCart(int userId) async {
    if (_loadedUserId == userId && _items.isNotEmpty) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final apiItems = await _service.getCartByUserId(userId);
      _items = apiItems;
      _loadedUserId = userId;
    } catch (e) {
      _error = errorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void addProduct(Product product, {int quantity = 1}) {
    final index = _items.indexWhere((item) => item.id == product.id);

    if (index >= 0) {
      final item = _items[index];
      _items[index] = item.copyWith(quantity: item.quantity + quantity);
    } else {
      _items.add(
        CartItem(
          id: product.id,
          title: product.title,
          price: product.price,
          quantity: quantity,
          discountPercentage: product.discountPercentage,
          thumbnail: product.thumbnail.isNotEmpty
              ? product.thumbnail
              : (product.images.isNotEmpty ? product.images.first : ''),
        ),
      );
    }

    notifyListeners();
  }

  void changeQuantity(int itemId, int change) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index < 0) return;

    final nextQuantity = _items[index].quantity + change;
    if (nextQuantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index] = _items[index].copyWith(quantity: nextQuantity);
    }

    notifyListeners();
  }

  void removeItem(int itemId) {
    _items.removeWhere((item) => item.id == itemId);
    notifyListeners();
  }

  CartItem? removeAt(int index) {
    if (index < 0 || index >= _items.length) return null;
    final removed = _items.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreItem(CartItem item, int index) {
    final existingIndex = _items.indexWhere((current) => current.id == item.id);
    if (existingIndex >= 0) {
      _items[existingIndex] = _items[existingIndex].copyWith(
        quantity: _items[existingIndex].quantity + item.quantity,
      );
    } else {
      _items.insert(index.clamp(0, _items.length), item);
    }
    notifyListeners();
  }

  void clear() {
    _items = [];
    _error = null;
    _isLoading = false;
    _loadedUserId = null;
    notifyListeners();
  }
}
