import 'package:get/get.dart';
import 'package:bamtol_market_app/models/login_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

class UserService extends GetxController {
  final Rx<LoginModel?> _currentUser = Rx<LoginModel?>(null);
  
  final _userStreamController = StreamController<LoginModel?>.broadcast();
  
  LoginModel? get currentUser => _currentUser.value;
  
  Stream<LoginModel?> get userStream => _userStreamController.stream;
  
  String get userAddress => _currentUser.value?.address ?? '아리동';
  
  String get userNickname => _currentUser.value?.nickname ?? '';
  
  bool get isLoggedIn => _currentUser.value != null;
  
  @override
  void onInit() {
    super.onInit();
    print('UserService onInit - Stream 등록');
    
    ever(_currentUser, (user) {
      print('사용자 변경 이벤트: ${user?.nickname ?? "로그아웃"}');
      _userStreamController.add(user);
    });
  }
  
  @override
  void onClose() {
    print('UserService onClose - Stream 해제');
    _userStreamController.close();
    super.onClose();
  }
  
  void setCurrentUser(LoginModel user) {
    _currentUser.value = user;
    print('현재 사용자 설정: ${user.nickname} (주소: ${user.address})');
  }
  
  void clearCurrentUser() {
    _currentUser.value = null;
    print('사용자 로그아웃');
  }

  Future<bool> checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;
    print('앱 최초 실행 여부: $isFirstLaunch');
    return isFirstLaunch;
  }

  Future<void> completeFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isFirstLaunch', false);
    print('앱 최초 실행 완료 처리됨');
  }
}
