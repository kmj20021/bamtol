import 'package:bamtol_market_app/models/product_model.dart';
import 'package:bamtol_market_app/services/product_service.dart';

class SellService {
  final ProductService _productService = ProductService();
  static int _nextId = 100;

  static const List<String> categories = [
    '디지털기기',
    '가구/인테리어',
    '유아물건',
    '생활/가공식품',
    '스포츠/레저',
    '여성잡화',
    '남성패션/잡화',
    '뷰티/미용',
    '도서/티켓/음반',
    '기타 중고물품',
  ];

  static const int maxImageCount = 10;

  Future<bool> addProduct({
    required String title,
    required int price,
    required String description,
    String? category,
    String location = '아리동',
    List<String> images = const [],
    String imageUrl = '',
  }) async {
    try {
      if (title.trim().isEmpty) {
        throw Exception('제목을 입력해주세요');
      }

      if (category == null || category.isEmpty) {
        throw Exception('카테고리를 선택해주세요');
      }

      if (!categories.contains(category)) {
        throw Exception('유효하지 않은 카테고리입니다');
      }

      if (description.trim().isEmpty) {
        throw Exception('상품 설명을 입력해주세요');
      }

      if (images.length > maxImageCount) {
        throw Exception('이미지는 최대 $maxImageCount개까지 추가할 수 있습니다');
      }

      final mainImageUrl = images.isNotEmpty ? images[0] : imageUrl;

      final newProduct = ProductModel(
        id: _nextId++,
        title: title.trim(),
        price: price,
        location: location.trim(),
        description: description.trim(),
        imageUrl: mainImageUrl,
        createdAt: DateTime.now().toIso8601String(),
        viewCount: 0,
        chatCount: 0,
        likeCount: 0,
      );
      
      final success = await _productService.addProduct(newProduct);
      
      if (success) {
        print('새 상품 추가됨: ${newProduct.title}');
        print('카테고리: $category');
        print('이미지 개수: ${images.length}');
        print('가격: ${price == 0 ? "나눔" : "${price}원"}');
      }
      
      return success;
    } catch (e) {
      print('상품 추가 실패: $e');
      rethrow;
    }
  }

  String? validateInput({
    required String title,
    String? category,
    required String price,
    required bool isFree,
    required String description,
  }) {
    if (title.trim().isEmpty) {
      return '제목을 입력해주세요';
    }

    if (category == null || category.isEmpty) {
      return '카테고리를 선택해주세요';
    }

    if (!isFree && price.trim().isEmpty) {
      return '가격을 입력해주세요 (나눔인 경우 나눔을 체크해주세요)';
    }

    if (description.trim().isEmpty) {
      return '상품 설명을 입력해주세요';
    }

    return null;
  }

  int parsePrice(String priceText, bool isFree) {
    if (isFree) {
      return 0;
    }
    
    final cleanedPrice = priceText.replaceAll(',', '').replaceAll('원', '').trim();
    return int.tryParse(cleanedPrice) ?? 0;
  }

  String formatPrice(int price) {
    if (price == 0) {
      return '나눔';
    }
    
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  bool canAddImage(int currentCount) {
    return currentCount < maxImageCount;
  }

  Map<String, dynamic> getInputStatus({
    required int imagesCount,
    required String title,
    String? category,
    required String priceText,
    required bool isFree,
    required String description,
    required String location,
  }) {
    return {
      'images': {
        'label': '이미지',
        'value': imagesCount > 0 ? '${imagesCount}개' : '미등록',
        'isCompleted': imagesCount > 0,
      },
      'title': {
        'label': '제목',
        'value': title.isNotEmpty ? '입력완료' : '미입력',
        'isCompleted': title.isNotEmpty,
      },
      'category': {
        'label': '카테고리',
        'value': category ?? '미선택',
        'isCompleted': category != null && category.isNotEmpty,
      },
      'price': {
        'label': '가격',
        'value': isFree ? '나눔' : (priceText.isNotEmpty ? '${priceText}원' : '미입력'),
        'isCompleted': isFree || priceText.isNotEmpty,
      },
      'description': {
        'label': '설명',
        'value': description.isNotEmpty ? '입력완료' : '미입력',
        'isCompleted': description.isNotEmpty,
      },
      'location': {
        'label': '거래장소',
        'value': location.isNotEmpty ? location : '미입력',
        'isCompleted': location.isNotEmpty,
      },
    };
  }
}
