import 'package:flutter/foundation.dart';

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

  // Tạo kho dữ liệu trắng tinh cho tài khoản mới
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
}

class UserDataService extends ChangeNotifier {
  static final UserDataService _instance = UserDataService._internal();
  factory UserDataService() => _instance;
  UserDataService._internal();

  final Map<String, UserData> _userStores = {};

  UserData getUserData(String username) {
    if (!_userStores.containsKey(username)) {
      _userStores[username] = UserData.createBlank(username);
    }
    return _userStores[username]!;
  }

  void updateUserData(String username, void Function(UserData data) updater) {
    final data = getUserData(username);
    updater(data);
    notifyListeners();
  }
}
