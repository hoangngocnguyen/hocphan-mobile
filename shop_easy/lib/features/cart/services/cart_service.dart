import 'package:dio/dio.dart';
import 'package:shop_easy/core/network/api_client.dart';
import 'package:shop_easy/features/cart/models/cart_item_model.dart';

class CartService {
  final Dio _dio;

  CartService({Dio? dio}) : _dio = dio ?? ApiClient.dio;

  Future<List<CartItem>> getCartByUserId(int userId) async {
    final response = await _dio.get('/carts/user/$userId');
    final data = response.data as Map<String, dynamic>;
    final rawCarts = data['carts'] as List<dynamic>? ?? const [];

    if (rawCarts.isEmpty) return [];

    final cart = rawCarts.first as Map<String, dynamic>;
    final rawProducts = cart['products'] as List<dynamic>? ?? const [];

    return rawProducts
        .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
