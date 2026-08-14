import 'dart:convert';
import 'package:flutter/foundation.dart';

class UserModel {
  final String username;
  final String password;
  final String displayName;
  final DateTime createdAt;
  bool isOnboarded;

  UserModel({
    required this.username,
    required this.password,
    required this.displayName,
    required this.createdAt,
    this.isOnboarded = false,
  });

  Map<String, dynamic> toJson() => {
    'username': username,
    'password': password,
    'displayName': displayName,
    'createdAt': createdAt.toIso8601String(),
    'isOnboarded': isOnboarded,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    username: json['username'] as String,
    password: json['password'] as String,
    displayName: json['displayName'] as String? ?? json['username'] as String,
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    isOnboarded: json['isOnboarded'] as bool? ?? false,
  );
}

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  UserModel? _currentUser;
  final Map<String, UserModel> _users = {};

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  // Đăng ký tài khoản mới với dữ liệu trắng
  Future<String?> register(String username, String password) async {
    final cleanUser = username.trim().toLowerCase();
    final cleanPass = password.trim();

    if (cleanUser.isEmpty) {
      return 'Vui lòng nhập tên tài khoản!';
    }
    if (cleanUser.length < 3) {
      return 'Tên tài khoản phải có ít nhất 3 ký tự!';
    }
    if (cleanPass.isEmpty || cleanPass.length < 4) {
      return 'Mật khẩu phải có ít nhất 4 ký tự!';
    }
    if (_users.containsKey(cleanUser)) {
      return 'Tài khoản này đã tồn tại, vui lòng chọn tên khác!';
    }

    final newUser = UserModel(
      username: cleanUser,
      password: cleanPass,
      displayName: username.trim(),
      createdAt: DateTime.now(),
      isOnboarded: false,
    );

    _users[cleanUser] = newUser;
    _currentUser = newUser;
    notifyListeners();
    return null; // Thành công
  }

  // Đăng nhập tài khoản
  Future<String?> login(String username, String password) async {
    final cleanUser = username.trim().toLowerCase();
    final cleanPass = password.trim();

    if (cleanUser.isEmpty) {
      return 'Vui lòng nhập tên tài khoản!';
    }
    if (cleanPass.isEmpty) {
      return 'Vui lòng nhập mật khẩu!';
    }

    final user = _users[cleanUser];
    if (user == null) {
      return 'Tài khoản không tồn tại! Hãy đăng ký tài khoản mới.';
    }
    if (user.password != cleanPass) {
      return 'Mật khẩu không chính xác!';
    }

    _currentUser = user;
    notifyListeners();
    return null; // Thành công
  }

  // Đăng xuất
  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // Đánh dấu đã hoàn thành Onboarding
  void setOnboarded(bool val) {
    if (_currentUser != null) {
      _currentUser!.isOnboarded = val;
      notifyListeners();
    }
  }
}
