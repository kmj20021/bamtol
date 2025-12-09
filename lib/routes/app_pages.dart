import 'package:get/get.dart';
import 'package:bamtol_market_app/screens/login_screen.dart';
import 'package:bamtol_market_app/screens/sign_up_screen.dart';
import 'package:bamtol_market_app/screens/home_screen.dart';
import 'package:bamtol_market_app/screens/product_detail_screen.dart';
import 'package:bamtol_market_app/screens/sell_screen.dart';
import 'package:bamtol_market_app/screens/login_page.dart';
import 'package:bamtol_market_app/screens/splash_screen.dart';
import 'app_routes.dart';

// GetX 라우팅 설정
class AppPages {
  static const initial = AppRoutes.login;

  static final routes = [
    // 로그인 화면
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(), // 내가 만든 페이지 (초기 화면)
    ),
    
    // LoginScreen 화면 (SNS 로그인 후 이동하는 화면)
    GetPage(
      name: AppRoutes.loginScreen,
      page: () => const LoginScreen(), 
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // 회원가입 화면
    GetPage(
      name: AppRoutes.signUp,
      page: () => const SignUpScreen(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // 스플래시 화면 (로그인 후)
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // 홈 화면
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // 상품 상세 화면
    GetPage(
      name: AppRoutes.productDetail,
      page: () => ProductDetailScreen(
        product: Get.arguments, // Get.arguments를 통해 상품 데이터 전달
      ),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // 판매 화면
    GetPage(
      name: AppRoutes.sell,
      page: () => const SellScreen(),
      transition: Transition.upToDown,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}
