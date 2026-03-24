import 'package:equatable/equatable.dart';
import '../../../../core/error/result.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

class AddGoal {
  final GoalsRepository repository;

  AddGoal(this.repository);

  Future<Result<void>> call(AddGoalParams params) async {
    final goal = Goal(
      id: params.id,
      userId: params.userId,
      title: params.title,
      description: params.description,
      priority: params.priority,
      category: params.category,
      targetDate: params.targetDate,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isCompleted: false,
      progress: 0.0,
      tags: params.tags,
    );

    return await repository.addGoal(goal);
  }
}

class AddGoalParams extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String description;
  final GoalPriority priority;
  final GoalCategory category;
  final DateTime targetDate;
  final List<String> tags;

  const AddGoalParams({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.priority,
    required this.category,
    required this.targetDate,
    required this.tags,
  });

  @override
  List<Object> get props => [
    id, userId, title, description, priority, category, targetDate, tags,
  ];
}
