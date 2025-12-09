import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:bamtol_market_app/models/product_model.dart';
import 'package:bamtol_market_app/services/home_service.dart';
import 'package:bamtol_market_app/services/user_service.dart';
import 'package:bamtol_market_app/routes/app_routes.dart';
import 'package:bamtol_market_app/screens/mockup/neighborhood_life.dart';
import 'package:bamtol_market_app/screens/mockup/near_me.dart';
import 'package:bamtol_market_app/screens/mockup/chat.dart';
import 'package:bamtol_market_app/screens/mockup/my_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    const NeighborhoodLifePage(),
    const NearMePage(),
    const ChatPage(),
    const MyPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      // root.dart 형식의 네비게이션 바 적용
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xff212123),
        selectedItemColor: const Color(0xffffffff),
        unselectedItemColor: const Color(0xffffffff),
        selectedFontSize: 11.0,
        unselectedFontSize: 11.0,
        onTap: (int pageIndex) { //
          setState(() {
            _currentIndex = pageIndex;
          });
        },
        items: [
          BottomNavigationBarItem(
            label: '홈',
            icon: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset('assets/svg/icons/home-off.svg'),
            ),
            activeIcon: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset('assets/svg/icons/home-on.svg'),
            ),
          ),
          BottomNavigationBarItem(
            label: '동네 생활',
            icon: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset('assets/svg/icons/arround-life-off.svg'),
            ),
            activeIcon: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset('assets/svg/icons/arround-life-on.svg'),
            ),
          ),
          BottomNavigationBarItem(
            label: '내 근처',
            icon: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset('assets/svg/icons/near-off.svg'),
            ),
            activeIcon: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset('assets/svg/icons/near-on.svg'),
            ),
          ),
          BottomNavigationBarItem(
            label: '채팅',
            icon: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset('assets/svg/icons/chat-off.svg'),
            ),
            activeIcon: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset('assets/svg/icons/chat-on.svg'),
            ),
          ),
          BottomNavigationBarItem(
            label: '나의 밤톨',
            icon: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset('assets/svg/icons/my-off.svg'),
            ),
            activeIcon: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset('assets/svg/icons/my-on.svg'),
            ),
          ),
        ],
      ),
    );
  }
}

// 홈 페이지 - GetX 방식으로 완전 리팩토링
class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // GetX Controller 사용 (없으면 생성, 있으면 재사용)
    // onInit()과 onClose()가 자동으로 생명주기 관리
    final HomeController controller = Get.put(HomeController());
    final UserService userService = Get.find<UserService>();

    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.grey.shade900,
        elevation: 0,
        title: Row(
          children: [
            // Obx로 감싸서 주소가 바뀔 때마다 자동으로 화면 업데이트!
            Obx(() => Text(
              userService.userAddress,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            )),
            const SizedBox(width: 4),
            SvgPicture.asset(
              'assets/svg/icons/bottom_arrow.svg',
              width: 12,
              height: 12,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(
              'assets/svg/icons/search.svg',
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
            onPressed: () {
              // 검색 기능
            },
          ),
          IconButton(
            icon: SvgPicture.asset(
              'assets/svg/icons/list.svg',
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
            onPressed: () {
              // 메뉴 기능
            },
          ),
          IconButton(
            icon: SvgPicture.asset(
              'assets/svg/icons/bell.svg',
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
            onPressed: () {
              // 알림 기능
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      // Obx로 로딩 상태 감지
      body: Obx(() => controller.isLoading.value
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.orange,
              ),
            )
          : Stack(
              children: [
                // Obx로 상품 목록 변화 감지
                Obx(() => ListView.separated(
                  itemCount: controller.products.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: Colors.grey.shade800,
                  ),
                  itemBuilder: (context, index) {
                    final product = controller.products[index];
                    return _buildProductItem(product);
                  },
                )),
                // 글쓰기 버튼
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: FloatingActionButton.extended(
                    onPressed: () {
                      // 상품 등록 페이지로 이동
                      Get.toNamed(AppRoutes.sell);
                    },
                    backgroundColor: Colors.orange,
                    icon: const Icon(
                      Icons.add,
                      color: Colors.white,
                      size: 24,
                    ),
                    label: const Text(
                      '내 물건 팔기',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            )),
    );
  }

  Widget _buildProductItem(ProductModel product) {
    return InkWell(
      onTap: () {
        // 상품 상세 페이지로 이동
        Get.toNamed(AppRoutes.productDetail, arguments: product);
      },
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 상품 이미지
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey.shade800,
                borderRadius: BorderRadius.circular(8),
              ),
              child: product.imageUrl.isEmpty
                  ? Center(
                      child: Icon(
                        Icons.image,
                        color: Colors.grey.shade600,
                        size: 40,
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        product.imageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
            ),
            const SizedBox(width: 16),
            
            // 상품 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 제목
                  Text(
                    product.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  
                  // 지역 · 시간
                  Text(
                    '${product.location} · ${product.relativeTime}',
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  
                  // 가격
                  Text(
                    product.price == 0 ? '나눔' : product.formattedPrice,
                    style: TextStyle(
                      color: product.price == 0 ? Colors.orange : Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // 채팅, 좋아요 아이콘
                  Row(
                    children: [
                      if (product.chatCount > 0) ...[
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${product.chatCount}',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      if (product.likeCount > 0) ...[
                        Icon(
                          Icons.favorite_border,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${product.likeCount}',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
