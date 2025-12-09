import 'package:flutter/material.dart';
import 'package:bamtol_market_app/components/btn.dart';
import 'package:get/get.dart';
import 'package:bamtol_market_app/routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget { // 최초 실행 여부 (_isFirstLaunch) 와 로딩 상태 (_isLoading) 를 관리하기 위해
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // 앱이 최초 실행인지 여부를 저장하는 변수
  bool _isFirstLaunch = true;
  // SharedPreferences 데이터 로딩 중인지 여부
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true; // 저장된 값이 없으면 기본값 true (최초 실행)
    
    // 상태 업데이트: 로딩 완료 및 최초 실행 여부 설정
    setState(() {
      _isFirstLaunch = isFirstLaunch;
      _isLoading = false;
    });

    // 재실행인 경우: 2초간 스플래시 화면 표시 후 로그인 화면으로 자동 이동
    if (!isFirstLaunch) {
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        Get.offNamed(AppRoutes.loginScreen);
      }
    }
  }

  Future<void> _completeFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isFirstLaunch', false); // 최초 실행 후 완료 처리
  }

  Widget _logoView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 99,
          height: 166,
          child: Image.asset('assets/images/logo_simbol.png'),
        ),
        const SizedBox(height: 40),
        const Text(
          '당신 근처의 밤톨 마켓',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 15),
        const Text(
          '중고 거래부터 동네 정보까지,\n지금 내 동네를 선택하고 시작해보세요!',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  /// '회원 가입 / 로그인' 텍스트와 양옆 구분선을 표시하는 위젯
  Widget _textDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 80.0),
      child: Row(
        children: [
          Expanded(child: Divider(color: Colors.white)), // Divider Em 
          Padding(
            padding: EdgeInsets.symmetric(vertical: 50.0, horizontal: 20),
            child: Text(
              '회원 가입 / 로그인',
              style: TextStyle(color: Colors.white),
            ),
          ),
          Expanded(child: Divider(color: Colors.white)),
        ],
      ),
    );
  }

  Widget _snsLoginBtn() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 80),
      child: Column(
        children: [
          // Google 로그인 버튼
          Btn(
            color: Colors.white,
            onTap: () async {
              await _completeFirstLaunch();
              Get.toNamed(AppRoutes.loginScreen);
            },
            child: Row(
              children: [
                Image.asset('assets/images/google.png'),
                const SizedBox(width: 30),
                const Text(
                  'Google로 계속하기',
                  style: TextStyle(color: Colors.black),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          // Apple 로그인 버튼
          Btn(
            color: Colors.black,
            onTap: () async {
              await _completeFirstLaunch();
              Get.toNamed(AppRoutes.loginScreen);
            },
            child: Row(
              children: [
                Image.asset('assets/images/apple.png'),
                const SizedBox(width: 17),
                const Text(
                  'Apple로 계속하기',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 최초 실행 시 표시되는 환영 화면
  /// 로고, 안내 텍스트, SNS 로그인 버튼으로 구성
  Widget _buildWelcomeScreen() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _logoView(),
        _textDivider(),
        _snsLoginBtn(),
      ],
    );
  }

  /// 재실행 시 표시되는 스플래시 화면
  /// 로고와 로딩 인디케이터만 표시하고 2초 후 로그인 화면으로 자동 이동
  Widget _buildSplashScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 120,
            height: 200,
            child: Image.asset('assets/images/logo_simbol.png'),
          ),
          const SizedBox(height: 20),
          const CircularProgressIndicator(
            color: Colors.orange,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade900, 
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.orange,
              ),
            )
          : _isFirstLaunch
              ? _buildWelcomeScreen()
              : _buildSplashScreen(), //스플레시 화면
    );
  }
}