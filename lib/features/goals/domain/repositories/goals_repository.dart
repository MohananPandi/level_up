import '../../../../core/error/result.dart';
import '../entities/goal.dart';

abstract class GoalsRepository {
  Future<Result<List<Goal>>> getGoals(String userId);
  Future<Result<Goal>> getGoalById(String goalId);
  Future<Result<void>> addGoal(Goal goal);
  Future<Result<void>> updateGoal(Goal goal);
  Future<Result<void>> deleteGoal(String goalId);
  Future<Result<List<Goal>>> searchGoals(String userId, String query);
  Future<Result<void>> syncWithRemote(String userId);
}
