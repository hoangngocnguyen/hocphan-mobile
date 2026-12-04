import 'package:dio/dio.dart';
import 'package:shop_easy/core/network/api_client.dart';
import 'package:shop_easy/features/product/models/product_model.dart';

class ProductService {
  final Dio _dio;

  ProductService({Dio? dio}) : _dio = dio ?? ApiClient.dio;

  /// Lấy danh sách sản phẩm có phân trang
  /// GET /products?limit=10&skip=0
  /// Trả về danh sách [Product] và tổng số sản phẩm [total]
  Future<({List<Product> products, int total})> getProducts({
    int limit = 10,
    int skip = 0,
  }) async {
    final response = await _dio.get(
      '/products',
      queryParameters: {
        'limit': limit,
        'skip': skip,
      },
    );

    final data = response.data;
    final List<dynamic> rawProducts = data['products'] as List<dynamic>;
    final products = rawProducts
        .map((json) => Product.fromJson(json as Map<String, dynamic>))
        .toList();
    final total = data['total'] as int;

    return (products: products, total: total);
  }

  /// Lấy chi tiết 1 sản phẩm theo ID
  /// GET /products/{id}
  Future<Product> getProductById(int id) async {
    final response = await _dio.get('/products/$id');
    return Product.fromJson(response.data as Map<String, dynamic>);
  }

  /// Tìm kiếm sản phẩm theo từ khóa
  /// GET /products/search?q={keyword}
  Future<List<Product>> searchProducts(String keyword) async {
    final response = await _dio.get(
      '/products/search',
      queryParameters: {'q': keyword},
    );
    final List<dynamic> rawProducts = response.data['products'] as List<dynamic>;
    return rawProducts
        .map((json) => Product.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Lấy danh sách tên danh mục
  /// GET /products/category-list
  Future<List<String>> getCategories() async {
    final response = await _dio.get('/products/category-list');
    return List<String>.from(response.data as List<dynamic>);
  }

  /// Lấy sản phẩm theo danh mục
  /// GET /products/category/{slug}
  Future<List<Product>> getProductsByCategory(String slug) async {
    final response = await _dio.get('/products/category/$slug');
    final List<dynamic> rawProducts = response.data['products'] as List<dynamic>;
    return rawProducts
        .map((json) => Product.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
