import 'package:get/get.dart';
import 'package:bamtol_market_app/models/product_model.dart';
import 'package:bamtol_market_app/services/product_service.dart';
import 'dart:async';

class HomeController extends GetxController {
  final ProductService _productService = ProductService();
  
  final RxList<ProductModel> products = <ProductModel>[].obs;
  
  final RxBool isLoading = true.obs;
  
  final RxBool hasError = false.obs;
  
  StreamSubscription? _productSubscription;
  
  @override
  void onInit() {
    super.onInit();
    print('HomeController onInit - Stream 등록');
    _initializeProductStream();
    loadProducts();
  }
  
  @override
  void onClose() {
    print('HomeController onClose - Stream 해제');
    _productSubscription?.cancel();
    super.onClose();
  }
  
  void _initializeProductStream() {
    _productSubscription = Stream.periodic(const Duration(seconds: 10)).listen((_) {
      print('Stream 이벤트 - 상품 목록 자동 갱신');
      loadProducts();
    });
  }
  
  Future<void> loadProducts() async {
    try {
      isLoading.value = true;
      hasError.value = false;
      
      print('상품 목록 로딩 시작...');
      final loadedProducts = await _productService.loadProducts();
      
      products.value = loadedProducts;
      print('상품 목록 로딩 완료: ${loadedProducts.length}개');
    } catch (e) {
      print('상품 로드 실패: $e');
      hasError.value = true;
      products.value = [];
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> refreshProducts() async {
    try {
      hasError.value = false;
      print('상품 목록 새로고침 시작...');
      
      final loadedProducts = await _productService.loadProducts();
      products.value = loadedProducts;
      
      print('상품 목록 새로고침 완료: ${loadedProducts.length}개');
    } catch (e) {
      print('상품 새로고침 실패: $e');
      hasError.value = true;
    }
  }
  
  Future<void> onProductAdded() async {
    print('새 상품 등록됨 - 목록 갱신');
    await refreshProducts();
  }
}
