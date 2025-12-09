class LoginModel {
  final String username;
  final String id;
  final String pw;
  final String nickname;
  final String address;
  
  LoginModel({
    required this.username,
    required this.id,
    required this.pw,
    required this.nickname,
    required this.address,
  });

  factory LoginModel.fromJson(Map<String, dynamic> json) {
    return LoginModel(
      username: json["username"],
      id: json["id"],
      pw: json["pw"],
      nickname: json["nickname"],
      address: json["address"] ?? "아리동",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "username": username,
      "id": id,
      "pw": pw,
      "nickname": nickname,
      "address": address,
    };
  }
}

