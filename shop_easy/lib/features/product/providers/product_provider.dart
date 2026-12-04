import 'package:flutter/foundation.dart';
import 'package:shop_easy/core/network/api_error.dart';
import 'package:shop_easy/features/product/models/product_model.dart';
import 'package:shop_easy/features/product/services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service;

  List<Product> _products = [];
  List<String> _categories = [];
  String? _selectedCategory;
  String _searchKeyword = '';
  Product? _selectedProduct;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _error;
  int _skip = 0;
  final int _limit = 10;
  int _queryVersion = 0;

  // Getters
  List<Product> get products => _products;
  List<String> get categories => _categories;
  String? get selectedCategory => _selectedCategory;
  String get searchKeyword => _searchKeyword;
  Product? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;

  ProductProvider({ProductService? service})
    : _service = service ?? ProductService();

  /// Load trang đầu tiên
  Future<void> fetchProducts() async {
    final queryVersion = ++_queryVersion;
    _isLoading = true;
    _error = null;
    _selectedCategory = null;
    _searchKeyword = '';
    _hasMore = true;
    notifyListeners();

    try {
      _skip = 0;
      final result = await _service.getProducts(limit: _limit, skip: _skip);
      if (queryVersion != _queryVersion) return;
      _products = result.products;
      _skip = _products.length;
      _hasMore = _products.length < result.total;
    } catch (e) {
      if (queryVersion != _queryVersion) return;
      _error = errorMessage(e);
    } finally {
      if (queryVersion == _queryVersion) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Load danh sách danh mục
  Future<void> fetchCategories() async {
    try {
      _categories = await _service.getCategories();
      notifyListeners();
    } catch (_) {
      // Giữ danh sách rỗng nếu tải danh mục thất bại.
    }
  }

  /// Lọc sản phẩm theo danh mục (null hoặc 'Tất cả' -> tải tất cả)
  Future<void> selectCategory(String? slug) async {
    if (slug == null) {
      await fetchProducts();
      return;
    }

    final queryVersion = ++_queryVersion;
    _selectedCategory = slug;
    _searchKeyword = '';
    _isLoading = true;
    _error = null;
    _hasMore = false;
    notifyListeners();

    try {
      final products = await _service.getProductsByCategory(slug);
      if (queryVersion != _queryVersion) return;
      _products = products;
    } catch (e) {
      if (queryVersion != _queryVersion) return;
      _error = errorMessage(e);
    } finally {
      if (queryVersion == _queryVersion) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Tìm kiếm sản phẩm
  Future<void> search(String keyword) async {
    final trimmed = keyword.trim();
    final queryVersion = ++_queryVersion;
    if (trimmed.isEmpty) {
      await fetchProducts();
      return;
    }

    _selectedCategory = null;
    _searchKeyword = trimmed;
    _isLoading = true;
    _error = null;
    _hasMore = false;
    notifyListeners();

    try {
      final products = await _service.searchProducts(trimmed);
      if (queryVersion != _queryVersion) return;
      _products = products;
    } catch (e) {
      if (queryVersion != _queryVersion) return;
      _error = errorMessage(e);
    } finally {
      if (queryVersion == _queryVersion) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Load thêm sản phẩm (infinite scroll / phân trang)
  Future<void> loadMore() async {
    if (_isLoadingMore ||
        !_hasMore ||
        _selectedCategory != null ||
        _searchKeyword.isNotEmpty) {
      return;
    }

    _isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _service.getProducts(limit: _limit, skip: _skip);
      _products.addAll(result.products);
      _skip = _products.length;
      _hasMore = _products.length < result.total;
    } catch (e) {
      _error = errorMessage(e);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Load chi tiết 1 sản phẩm theo ID
  Future<void> fetchProductDetail(int id) async {
    _isLoading = true;
    _error = null;
    _selectedProduct = null;
    notifyListeners();

    try {
      _selectedProduct = await _service.getProductById(id);
    } catch (e) {
      _error = errorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh danh sách (pull-to-refresh)
  Future<void> refresh() async {
    if (_selectedCategory != null) {
      await selectCategory(_selectedCategory);
      return;
    }
    if (_searchKeyword.isNotEmpty) {
      await search(_searchKeyword);
      return;
    }
    await fetchProducts();
  }
}
