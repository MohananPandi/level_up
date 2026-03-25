import 'package:hive/hive.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/models/goal_model.dart';

abstract class GoalsLocalDataSource {
  Future<List<GoalModel>> getGoals(String userId);
  Future<GoalModel> getGoalById(String goalId);
  Future<void> addGoal(GoalModel goal);
  Future<void> updateGoal(GoalModel goal);
  Future<void> deleteGoal(String goalId);
  Future<void> cacheGoals(List<GoalModel> goals);
  Future<List<GoalModel>> searchGoals(String userId, String query);
}

class GoalsLocalDataSourceImpl implements GoalsLocalDataSource {
  final Box box;

  GoalsLocalDataSourceImpl(this.box);

  @override
  Future<List<GoalModel>> getGoals(String userId) async {
    try {
      final goalsData = box.values
          .cast<Map<String, dynamic>>()
          .where((data) => data['userId'] == userId)
          .map((data) => GoalModel.fromJson(Map<String, dynamic>.from(data)))
          .toList();

      return goalsData;
    } catch (e) {
      throw CacheException('Failed to get cached goals');
    }
  }

  @override
  Future<GoalModel> getGoalById(String goalId) async {
    try {
      final goalData = box.get(goalId);
      if (goalData == null) {
        throw CacheException('Goal not found in cache');
      }
      return GoalModel.fromJson(Map<String, dynamic>.from(goalData));
    } catch (e) {
      throw CacheException('Failed to get cached goal');
    }
  }

  @override
  Future<void> addGoal(GoalModel goal) async {
    try {
      await box.put(goal.id, goal.toJson());
    } catch (e) {
      throw CacheException('Failed to cache goal');
    }
  }

  @override
  Future<void> updateGoal(GoalModel goal) async {
    try {
      await box.put(goal.id, goal.toJson());
    } catch (e) {
      throw CacheException('Failed to update cached goal');
    }
  }

  @override
  Future<void> deleteGoal(String goalId) async {
    try {
      await box.delete(goalId);
    } catch (e) {
      throw CacheException('Failed to delete cached goal');
    }
  }

  @override
  Future<void> cacheGoals(List<GoalModel> goals) async {
    try {
      final goalsMap = {
        for (var goal in goals) goal.id: goal.toJson()
      };
      await box.putAll(goalsMap);
    } catch (e) {
      throw CacheException('Failed to cache goals');
    }
  }

  @override
  Future<List<GoalModel>> searchGoals(String userId, String query) async {
    try {
      final allGoals = await getGoals(userId);
      return allGoals.where((goal) =>
      goal.title.toLowerCase().contains(query.toLowerCase()) ||
          goal.description.toLowerCase().contains(query.toLowerCase())).toList();
    } catch (e) {
      throw CacheException('Failed to search goals');
    }
  }
}
