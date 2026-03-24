import 'package:equatable/equatable.dart';
import '../../../../core/error/result.dart';
import '../repositories/goals_repository.dart';

class DeleteGoal {
  final GoalsRepository repository;

  DeleteGoal(this.repository);

  Future<Result<void>> call(DeleteGoalParams params) async {
    return await repository.deleteGoal(params.goalId);
  }
}

class DeleteGoalParams extends Equatable {
  final String goalId;

  const DeleteGoalParams(this.goalId);

  @override
  List<Object> get props => [goalId];
}
