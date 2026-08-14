import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  bool _isInitialized = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => _isInitialized;

  // Khởi tạo & Tự động khôi phục phiên đăng nhập từ LocalStorage
  Future<void> init() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();

      // 1. Nạp danh sách tất cả tài khoản đã đăng ký
      final usersRaw = prefs.getString('saved_users_map');
      if (usersRaw != null && usersRaw.isNotEmpty) {
        final Map<String, dynamic> decoded = jsonDecode(usersRaw);
        decoded.forEach((key, value) {
          _users[key] = UserModel.fromJson(Map<String, dynamic>.from(value));
        });
      }

      // 2. Nạp tên tài khoản đang duy trì đăng nhập (Auto-Login)
      final activeUser = prefs.getString('active_logged_in_username');
      if (activeUser != null && _users.containsKey(activeUser)) {
        _currentUser = _users[activeUser];
      }
    } catch (e) {
      debugPrint('Lỗi khôi phục phiên đăng nhập: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  // Lưu phiên đăng nhập & danh sách người dùng vào ổ đĩa/bộ nhớ trình duyệt
  Future<void> _saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Lưu danh sách tài khoản
      final Map<String, dynamic> usersJsonMap = {};
      _users.forEach((key, value) {
        usersJsonMap[key] = value.toJson();
      });
      await prefs.setString('saved_users_map', jsonEncode(usersJsonMap));

      // Lưu tài khoản đang đăng nhập
      if (_currentUser != null) {
        await prefs.setString('active_logged_in_username', _currentUser!.username);
      } else {
        await prefs.remove('active_logged_in_username');
      }
    } catch (e) {
      debugPrint('Lỗi ghi nhớ phiên đăng nhập: $e');
    }
  }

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
    await _saveState();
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
    await _saveState();
    notifyListeners();
    return null; // Thành công
  }

  // Đăng xuất (Chỉ khi bấm nút này mới xóa phiên đăng nhập)
  Future<void> logout() async {
    _currentUser = null;
    await _saveState();
    notifyListeners();
  }

  // Đánh dấu đã hoàn thành Onboarding
  Future<void> setOnboarded(bool val) async {
    if (_currentUser != null) {
      _currentUser!.isOnboarded = val;
      await _saveState();
      notifyListeners();
    }
  }
}
