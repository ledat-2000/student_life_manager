import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserData {
  final String username;

  // Tài chính
  double weeklyBudget;
  double weeklySpent;
  List<Map<String, dynamic>> incomeSources;
  List<Map<String, dynamic>> transactionHistory;
  List<Map<String, dynamic>> savingsGoals;
  List<Map<String, dynamic>> subscriptions;

  // Sức khỏe & Calo
  double calorieTarget;
  double calorieConsumed;
  double calorieBurned;
  double waterTargetMl;
  double waterConsumedMl;
  List<Map<String, dynamic>> mealLogs;

  // Học tập & Thời khóa biểu
  List<Map<String, dynamic>> studySlots;
  List<Map<String, dynamic>> focusHistory;

  // Sự kiện
  List<Map<String, dynamic>> events;

  UserData({
    required this.username,
    this.weeklyBudget = 0,
    this.weeklySpent = 0,
    List<Map<String, dynamic>>? incomeSources,
    List<Map<String, dynamic>>? transactionHistory,
    List<Map<String, dynamic>>? savingsGoals,
    List<Map<String, dynamic>>? subscriptions,
    this.calorieTarget = 2000,
    this.calorieConsumed = 0,
    this.calorieBurned = 0,
    this.waterTargetMl = 2000,
    this.waterConsumedMl = 0,
    List<Map<String, dynamic>>? mealLogs,
    List<Map<String, dynamic>>? studySlots,
    List<Map<String, dynamic>>? focusHistory,
    List<Map<String, dynamic>>? events,
  })  : incomeSources = incomeSources ?? [],
        transactionHistory = transactionHistory ?? [],
        savingsGoals = savingsGoals ?? [],
        subscriptions = subscriptions ?? [],
        mealLogs = mealLogs ?? [],
        studySlots = studySlots ?? [],
        focusHistory = focusHistory ?? [],
        events = events ?? [];

  factory UserData.createBlank(String username) {
    return UserData(
      username: username,
      weeklyBudget: 0,
      weeklySpent: 0,
      incomeSources: [],
      transactionHistory: [],
      savingsGoals: [],
      subscriptions: [],
      calorieTarget: 2000,
      calorieConsumed: 0,
      calorieBurned: 0,
      waterTargetMl: 2000,
      waterConsumedMl: 0,
      mealLogs: [],
      studySlots: [],
      focusHistory: [
        {'day': 'T2', 'minutes': 0},
        {'day': 'T3', 'minutes': 0},
        {'day': 'T4', 'minutes': 0},
        {'day': 'T5', 'minutes': 0},
        {'day': 'T6', 'minutes': 0},
        {'day': 'T7', 'minutes': 0},
        {'day': 'CN', 'minutes': 0},
      ],
      events: [],
    );
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'weeklyBudget': weeklyBudget,
        'weeklySpent': weeklySpent,
        'incomeSources': incomeSources,
        'transactionHistory': transactionHistory,
        'savingsGoals': savingsGoals,
        'subscriptions': subscriptions,
        'calorieTarget': calorieTarget,
        'calorieConsumed': calorieConsumed,
        'calorieBurned': calorieBurned,
        'waterTargetMl': waterTargetMl,
        'waterConsumedMl': waterConsumedMl,
        'mealLogs': mealLogs,
        'studySlots': studySlots,
        'focusHistory': focusHistory,
        'events': events,
      };

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      username: json['username'] as String? ?? 'guest',
      weeklyBudget: (json['weeklyBudget'] as num?)?.toDouble() ?? 0,
      weeklySpent: (json['weeklySpent'] as num?)?.toDouble() ?? 0,
      incomeSources: (json['incomeSources'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [],
      transactionHistory: (json['transactionHistory'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [],
      savingsGoals: (json['savingsGoals'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [],
      subscriptions: (json['subscriptions'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [],
      calorieTarget: (json['calorieTarget'] as num?)?.toDouble() ?? 2000,
      calorieConsumed: (json['calorieConsumed'] as num?)?.toDouble() ?? 0,
      calorieBurned: (json['calorieBurned'] as num?)?.toDouble() ?? 0,
      waterTargetMl: (json['waterTargetMl'] as num?)?.toDouble() ?? 2000,
      waterConsumedMl: (json['waterConsumedMl'] as num?)?.toDouble() ?? 0,
      mealLogs: (json['mealLogs'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [],
      studySlots: (json['studySlots'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [],
      focusHistory: (json['focusHistory'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [],
      events: (json['events'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [],
    );
  }
}

class UserDataService extends ChangeNotifier {
  static final UserDataService _instance = UserDataService._internal();
  factory UserDataService() => _instance;
  UserDataService._internal();

  final Map<String, UserData> _userStores = {};

  UserData getUserData(String username) {
    if (!_userStores.containsKey(username)) {
      _userStores[username] = UserData.createBlank(username);
      _loadFromDisk(username);
    }
    return _userStores[username]!;
  }

  Future<void> _loadFromDisk(String username) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('user_data_$username');
      if (raw != null && raw.isNotEmpty) {
        final Map<String, dynamic> json = jsonDecode(raw);
        _userStores[username] = UserData.fromJson(json);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Lỗi nạp dữ liệu user $username: $e');
    }
  }

  Future<void> saveToDisk(String username) async {
    try {
      final data = getUserData(username);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data_$username', jsonEncode(data.toJson()));
    } catch (e) {
      debugPrint('Lỗi lưu dữ liệu user $username: $e');
    }
  }

  void updateUserData(String username, void Function(UserData data) updater) {
    final data = getUserData(username);
    updater(data);
    saveToDisk(username);
    notifyListeners();
  }
}
