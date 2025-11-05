import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../database/database_helper.dart';

class ProductRepository {
  final ApiService _apiService = ApiService();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Fetch products with offline-first approach
  // 1. Try to fetch from API and update database
  // 2. If API fails, load from database
  Future<List<Product>> getProducts({bool forceRefresh = false}) async {
    try {
      // Try to fetch from API
      final products = await _apiService.fetchProducts();

      // Try to save to database for offline use
      // On web platform, database might fail, but we should still return API data
      try {
        await _dbHelper.insertProducts(products);
        debugPrint('Successfully cached ${products.length} products in database');
      } catch (dbError) {
        debugPrint('Database insertion failed (web platform limitation): $dbError');
        // Continue anyway - return the products from API
      }

      return products;
    } catch (e) {
      // If API fails, try to load from database
      debugPrint('API fetch failed, attempting to load from database: $e');

      try {
        final localProducts = await _dbHelper.getAllProducts();

        if (localProducts.isEmpty) {
          throw Exception('No internet connection and no cached data available');
        }

        debugPrint('Loaded ${localProducts.length} products from local database');
        return localProducts;
      } catch (dbError) {
        debugPrint('Database fetch also failed: $dbError');
        throw Exception('Unable to load products. Please check your internet connection.');
      }
    }
  }

  // Get a single product by ID
  Future<Product?> getProductById(int id) async {
    try {
      // Try to fetch from API first
      final product = await _apiService.fetchProductById(id);
      return product;
    } catch (e) {
      // If API fails, load from database
      return await _dbHelper.getProductById(id);
    }
  }

  // Get products from local database only (no network call)
  Future<List<Product>> getLocalProducts() async {
    return await _dbHelper.getAllProducts();
  }

  // Get all categories
  Future<List<String>> getCategories() async {
    return await _dbHelper.getAllCategories();
  }

  // Check if we have cached data
  Future<bool> hasCachedData() async {
    final count = await _dbHelper.getProductsCount();
    return count > 0;
  }

  // ============ FAVORITES OPERATIONS ============
  // Note: On web platform, favorites won't persist due to database limitations

  Future<void> addToFavorites(int productId) async {
    try {
      await _dbHelper.addFavorite(productId);
    } catch (e) {
      debugPrint('Add to favorites failed (web platform limitation): $e');
      throw Exception('Favorites not supported on web platform');
    }
  }

  Future<void> removeFromFavorites(int productId) async {
    try {
      await _dbHelper.removeFavorite(productId);
    } catch (e) {
      debugPrint('Remove from favorites failed (web platform limitation): $e');
      throw Exception('Favorites not supported on web platform');
    }
  }

  Future<bool> isFavorite(int productId) async {
    try {
      return await _dbHelper.isFavorite(productId);
    } catch (e) {
      debugPrint('Check favorite failed (web platform limitation): $e');
      return false; // Default to not favorite on web
    }
  }

  Future<List<Product>> getFavoriteProducts() async {
    try {
      return await _dbHelper.getFavoriteProducts();
    } catch (e) {
      debugPrint('Get favorites failed (web platform limitation): $e');
      return []; // Return empty list on web
    }
  }

  Future<List<int>> getFavoriteIds() async {
    try {
      return await _dbHelper.getAllFavoriteIds();
    } catch (e) {
      debugPrint('Get favorite IDs failed (web platform limitation): $e');
      return []; // Return empty list on web
    }
  }

  // Toggle favorite status
  Future<bool> toggleFavorite(int productId) async {
    try {
      final isFav = await isFavorite(productId);

      if (isFav) {
        await removeFromFavorites(productId);
        return false;
      } else {
        await addToFavorites(productId);
        return true;
      }
    } catch (e) {
      debugPrint('Toggle favorite failed: $e');
      throw Exception('Favorites not supported on web platform');
    }
  }
}
