import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:bamtol_market_app/models/login_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginService {
  static const String _assetPath = 'assets/data/login_data.json';
  static const String _userDataKey = 'user_data';
  
  Future<List<LoginModel>> loadUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? savedData = prefs.getString(_userDataKey);
      
      if (savedData != null && savedData.isNotEmpty) {
        final List<dynamic> data = json.decode(savedData);
        return data.map((json) => LoginModel.fromJson(json)).toList();
      } else {
        final String response = await rootBundle.loadString(_assetPath);
        final List<dynamic> data = json.decode(response);
        final users = data.map((json) => LoginModel.fromJson(json)).toList();
        
        await _saveUsers(users);
        
        return users;
      }
    } catch (e) {
      print('사용자 데이터 로드 실패: $e');
      return [];
    }
  }
  
  Future<void> _saveUsers(List<LoginModel> users) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonData = users.map((user) => user.toJson()).toList();
      final jsonString = json.encode(jsonData);
      await prefs.setString(_userDataKey, jsonString);
      print('사용자 데이터 저장 완료 (총 ${users.length}명)');
    } catch (e) {
      print('사용자 데이터 저장 실패: $e');
    }
  }

  Future<LoginModel?> login(String id, String password) async {
    final users = await loadUsers();
    try {
      return users.firstWhere(
        (user) => user.id == id && user.pw == password,
      );
    } catch (e) {
      return null;
    }
  }

  Future<bool> isIdAvailable(String id) async {
    final users = await loadUsers();
    return !users.any((user) => user.id == id);
  }

  Future<bool> isNicknameAvailable(String nickname) async {
    final users = await loadUsers();
    return !users.any((user) => user.nickname == nickname);
  }

  Future<bool> signUp(LoginModel newUser) async {
    try {
      final users = await loadUsers();
      
      if (!await isIdAvailable(newUser.id)) {
        print('이미 사용 중인 아이디입니다.');
        return false;
      }
      
      if (!await isNicknameAvailable(newUser.nickname)) {
        print('이미 사용 중인 닉네임입니다.');
        return false;
      }
      
      users.add(newUser);
      
      await _saveUsers(users);
      
      print('회원가입 성공! 사용자: ${newUser.nickname} (${newUser.id})');
      
      return true;
    } catch (e) {
      print('회원가입 실패: $e');
      return false;
    }
  }
}