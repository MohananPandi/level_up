import 'package:hive_flutter/hive_flutter.dart';
import '../models/goal_model.dart';
import '../models/goal_model.g.dart';
import '../models/user_model.dart';
import '../models/user_model.g.dart';


class StorageService {
  static const String userBox = 'userBox';
  static const String goalBox = 'goalBox';
  static const String authBox = 'authBox';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(UserModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(GoalStatusAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(GoalPriorityAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(GoalCategoryAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(GoalModelAdapter());
    }

    // Open boxes
    await Hive.openBox<UserModel>(userBox);
    await Hive.openBox<GoalModel>(goalBox);
    await Hive.openBox(authBox);
  }

  // User methods
  static Box<UserModel> get _userBox => Hive.box<UserModel>(userBox);
  static Box<GoalModel> get _goalBox => Hive.box<GoalModel>(goalBox);
  static Box get _authBox => Hive.box(authBox);

  static Future<void> saveUser(UserModel user) async {
    await _userBox.put('current_user', user);
  }

  static UserModel? getCurrentUser() {
    return _userBox.get('current_user');
  }

  static Future<void> saveGoal(GoalModel goal) async {
    await _goalBox.put(goal.id, goal);
  }

  static Future<void> deleteGoal(String id) async {
    await _goalBox.delete(id);
  }

  static List<GoalModel> getUserGoals(String userId) {
    return _goalBox.values.where((goal) => goal.userId == userId).toList();
  }

  static Future<void> setLoggedIn(bool isLoggedIn) async {
    await _authBox.put('is_logged_in', isLoggedIn);
  }

  static bool isLoggedIn() {
    return _authBox.get('is_logged_in', defaultValue: false);
  }

  static Future<void> logout() async {
    await _authBox.clear();
    await _userBox.clear();
  }
}
