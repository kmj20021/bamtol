import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bamtol_market_app/routes/app_routes.dart';

class MyPage extends StatelessWidget {
  const MyPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.grey.shade900,
        elevation: 0,
        title: const Text(
          '나의 밤톨',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 프로필 영역
            Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.grey.shade700,
                      child: Icon(
                        Icons.person,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '사용자명',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '아리동',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.settings,
                        color: Colors.white,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),

            Divider(
                height: 1,
                color: Colors.grey.shade800,
              ),

            // 메뉴 목록
            _buildMenuItem(Icons.receipt_long, '내 판매 내역'),
            _buildMenuItem(Icons.shopping_bag, '내 구매 내역'),
            _buildMenuItem(Icons.favorite_border, '관심 목록'),
            
            const SizedBox(height: 8),
            Divider(
              height: 1,
              color: Colors.grey.shade800,
            ),
            const SizedBox(height: 8),

            _buildMenuItem(Icons.account_circle, '내 정보'),
            _buildMenuItem(Icons.notifications_none, '알림 설정'),
            _buildMenuItem(Icons.help_outline, '고객센터'),
            
            const SizedBox(height: 8),
            Divider(
              height: 1,
              color: Colors.grey.shade800,
            ),
            const SizedBox(height: 8),

            _buildMenuItem(Icons.logout, '로그아웃', showArrow: false),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {bool showArrow = true}) {
    return ListTile(
      leading: Icon(
        icon,
        color: Colors.white,
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
        ),
      ),
      trailing: showArrow
          ? const Icon(
              Icons.chevron_right,
              color: Colors.grey,
            )
          : null,
      onTap: () async {
        if (title == '로그아웃') {
          // SharedPreferences에서 isFirstLaunch를 false로 설정 (스플래시 화면 표시)
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isFirstLaunch', false);
          
          // 로그인 페이지로 이동 (스택 초기화)
          Get.offAllNamed(AppRoutes.login);
        }
      },
    );
  }
}
