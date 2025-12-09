import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bamtol_market_app/routes/app_pages.dart';
import 'package:bamtol_market_app/services/user_service.dart';

void main() {
  // GetX 서비스 전역 등록 (앱 시작 시 한 번만 생성)
  Get.put(UserService(), permanent: true);
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: '밤톨 마켓',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        useMaterial3: true,
      ),
      // GetX 라우팅 설정
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}
