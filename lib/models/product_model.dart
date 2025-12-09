class ProductModel {
  final int id;
  final String title;
  final int price;
  final String location;
  final String description;
  final String imageUrl;
  final String createdAt;
  final int viewCount;
  final int chatCount;
  final int likeCount;
  final String? category; // 카테고리 필드 추가

  ProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.location,
    required this.description,
    required this.imageUrl,
    required this.createdAt,
    required this.viewCount,
    required this.chatCount,
    required this.likeCount,
    this.category,
  });

  // JSON에서 ProductModel로 변환
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      title: json['title'],
      price: json['price'],
      location: json['location'],
      description: json['description'],
      imageUrl: json['imageUrl'],
      createdAt: json['createdAt'],
      viewCount: json['viewCount'],
      chatCount: json['chatCount'],
      likeCount: json['likeCount'],
      category: json['category'],
    );
  }

  // ProductModel을 JSON으로 변환
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'location': location,
      'description': description,
      'imageUrl': imageUrl,
      'createdAt': createdAt,
      'viewCount': viewCount,
      'chatCount': chatCount,
      'likeCount': likeCount,
      'category': category,
    };
  }

  // 가격을 포맷팅해서 반환 (예: 1000000 -> "1,000,000원")
  String get formattedPrice {
    return '${price.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        )}원';
  }

  // 작성 시간을 상대적으로 표시 (예: "3시간 전", "2일 전")
  String get relativeTime {
    final now = DateTime.now();
    final createdTime = DateTime.parse(createdAt);
    final difference = now.difference(createdTime);

    if (difference.inMinutes < 1) {
      return '방금 전';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}분 전';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}시간 전';
    } else if (difference.inDays < 30) {
      return '${difference.inDays}일 전';
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()}개월 전';
    } else {
      return '${(difference.inDays / 365).floor()}년 전';
    }
  }
}
