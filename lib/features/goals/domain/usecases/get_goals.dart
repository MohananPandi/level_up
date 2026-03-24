import '../../../../core/error/result.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

class GetGoals {
  final GoalsRepository repository;

  GetGoals(this.repository);

  Future<Result<List<Goal>>> call(String userId) async {
    return await repository.getGoals(userId);
  }
}
