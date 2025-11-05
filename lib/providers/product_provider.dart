import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../repository/product_repository.dart';

enum DataState { loading, loaded, error, empty }

class ProductProvider with ChangeNotifier {
  final ProductRepository _repository = ProductRepository();

  // All products
  List<Product> _products = [];
  DataState _productsState = DataState.loading;
  String? _errorMessage;

  // Favorites
  List<Product> _favoriteProducts = [];
  Set<int> _favoriteIds = {};
  DataState _favoritesState = DataState.loaded;

  // Categories
  List<String> _categories = [];

  // Getters
  List<Product> get products => _products;
  DataState get productsState => _productsState;
  String? get errorMessage => _errorMessage;

  List<Product> get favoriteProducts => _favoriteProducts;
  DataState get favoritesState => _favoritesState;
  Set<int> get favoriteIds => _favoriteIds;

  List<String> get categories => _categories;

  // Initialize and load products
  Future<void> loadProducts({bool forceRefresh = false}) async {
    _productsState = DataState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _repository.getProducts(forceRefresh: forceRefresh);

      if (_products.isEmpty) {
        _productsState = DataState.empty;
      } else {
        _productsState = DataState.loaded;
        await _loadCategories();
      }
    } catch (e) {
      _productsState = DataState.error;
      _errorMessage = e.toString();
    }

    notifyListeners();
  }

  // Load categories from products
  Future<void> _loadCategories() async {
    try {
      _categories = await _repository.getCategories();
    } catch (e) {
      _categories = [];
    }
  }

  // Load favorites
  Future<void> loadFavorites() async {
    _favoritesState = DataState.loading;
    notifyListeners();

    try {
      _favoriteProducts = await _repository.getFavoriteProducts();
      _favoriteIds = (await _repository.getFavoriteIds()).toSet();

      _favoritesState =
          _favoriteProducts.isEmpty ? DataState.empty : DataState.loaded;
    } catch (e) {
      _favoritesState = DataState.error;
    }

    notifyListeners();
  }

  // Toggle favorite
  // Returns error message if failed, null if successful
  Future<String?> toggleFavorite(int productId) async {
    try {
      final isNowFavorite = await _repository.toggleFavorite(productId);

      if (isNowFavorite) {
        _favoriteIds.add(productId);
      } else {
        _favoriteIds.remove(productId);
      }

      // Reload favorites list
      await loadFavorites();
      return null; // Success
    } catch (e) {
      // Handle error and return message
      debugPrint('Error toggling favorite: $e');
      return 'Favorites are not supported on web platform. Please use Android or Windows app for full functionality.';
    }
  }

  // Check if a product is favorite
  bool isFavorite(int productId) {
    return _favoriteIds.contains(productId);
  }

  // Get product by ID
  Product? getProductById(int id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  // Filter products by search query
  List<Product> filterProducts(String query, String? selectedCategory) {
    List<Product> filtered = _products;

    // Filter by category
    if (selectedCategory != null && selectedCategory.isNotEmpty) {
      filtered = filtered
          .where((product) => product.category == selectedCategory)
          .toList();
    }

    // Filter by search query
    if (query.isNotEmpty) {
      filtered = filtered.where((product) {
        return product.title.toLowerCase().contains(query.toLowerCase()) ||
            product.description.toLowerCase().contains(query.toLowerCase()) ||
            product.brand.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }

    return filtered;
  }

  // Filter favorites by search query
  List<Product> filterFavorites(String query, String? selectedCategory) {
    List<Product> filtered = _favoriteProducts;

    // Filter by category
    if (selectedCategory != null && selectedCategory.isNotEmpty) {
      filtered = filtered
          .where((product) => product.category == selectedCategory)
          .toList();
    }

    // Filter by search query
    if (query.isNotEmpty) {
      filtered = filtered.where((product) {
        return product.title.toLowerCase().contains(query.toLowerCase()) ||
            product.description.toLowerCase().contains(query.toLowerCase()) ||
            product.brand.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }

    return filtered;
  }
}
