import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:bamtol_market_app/models/product_model.dart';

class ProductService {
  static const String _assetPath = 'assets/data/product_data.json';
  static List<ProductModel>? _cachedProducts;

  Future<List<ProductModel>> loadProducts() async {
    try {
      if (_cachedProducts != null) {
        return List.from(_cachedProducts!);
      }

      final String response = await rootBundle.loadString(_assetPath);
      final List<dynamic> data = json.decode(response);
      _cachedProducts = data.map((json) => ProductModel.fromJson(json)).toList();
      return List.from(_cachedProducts!);
    } catch (e) {
      print('상품 데이터 로드 실패: $e');
      return [];
    }
  }

  Future<bool> addProduct(ProductModel product) async {
    try {
      if (_cachedProducts == null) {
        await loadProducts();
      }
      _cachedProducts!.insert(0, product);
      return true;
    } catch (e) {
      print('상품 추가 실패: $e');
      return false;
    }
  }
}
