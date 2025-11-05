import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String baseUrl = 'https://dummyjson.com';

  // Fetch all products from the API
  Future<List<Product>> fetchProducts() async {
    try {
      debugPrint('Fetching products from: $baseUrl/products?limit=100');

      final response = await http.get(
        Uri.parse('$baseUrl/products?limit=100'),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Connection timeout - please check your internet connection');
        },
      );

      debugPrint('API Response Status: ${response.statusCode}');
      debugPrint('Response body length: ${response.body.length}');

      if (response.statusCode == 200 || response.statusCode == 304) {
        // Handle both 200 (OK) and 304 (Not Modified) responses
        if (response.body.isEmpty) {
          debugPrint('Empty response body, throwing error to use cache');
          throw Exception('Empty response body');
        }

        final data = json.decode(response.body);
        final products = (data['products'] as List)
            .map((item) => Product.fromJson(item))
            .toList();
        debugPrint('Successfully fetched ${products.length} products');
        return products;
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching products: $e');
      rethrow; // Rethrow to let repository handle fallback to database
    }
  }

  // Fetch a single product by ID
  Future<Product> fetchProductById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/$id'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Product.fromJson(data);
      } else {
        throw Exception('Failed to load product: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch product: $e');
    }
  }
}
