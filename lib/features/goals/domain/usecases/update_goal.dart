import 'package:equatable/equatable.dart';
import '../../../../core/error/result.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

class UpdateGoal {
  final GoalsRepository repository;

  UpdateGoal(this.repository);

  Future<Result<void>> call(UpdateGoalParams params) async {
    final goal = Goal(
      id: params.id,
      userId: params.userId,
      title: params.title,
      description: params.description,
      priority: params.priority,
      category: params.category,
      targetDate: params.targetDate,
      createdAt: params.createdAt,
      updatedAt: DateTime.now(),
      isCompleted: params.isCompleted,
      progress: params.progress,
      tags: params.tags,
    );

    return await repository.updateGoal(goal);
  }
}

class UpdateGoalParams extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String description;
  final GoalPriority priority;
  final GoalCategory category;
  final DateTime targetDate;
  final DateTime createdAt;
  final bool isCompleted;
  final double progress;
  final List<String> tags;

  const UpdateGoalParams({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.priority,
    required this.category,
    required this.targetDate,
    required this.createdAt,
    required this.isCompleted,
    required this.progress,
    required this.tags,
  });

  factory UpdateGoalParams.fromGoal(Goal goal) {
    return UpdateGoalParams(
      id: goal.id,
      userId: goal.userId,
      title: goal.title,
      description: goal.description,
      priority: goal.priority,
      category: goal.category,
      targetDate: goal.targetDate,
      createdAt: goal.createdAt,
      isCompleted: goal.isCompleted,
      progress: goal.progress,
      tags: goal.tags,
    );
  }

  @override
  List<Object> get props => [
    id, userId, title, description, priority, category,
    targetDate, createdAt, isCompleted, progress, tags,
  ];
}
