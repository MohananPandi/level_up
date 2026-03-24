import 'package:equatable/equatable.dart';
import '../../../../core/models/goal_model.dart';

abstract class GoalsState extends Equatable {
  const GoalsState();
  @override List<Object> get props => [];
}

class GoalsInitial extends GoalsState {}
class GoalsLoading extends GoalsState {}

class GoalsLoaded extends GoalsState {
  final List<GoalModel> goals;
  final bool isAdding;

  const GoalsLoaded({required this.goals, this.isAdding = false});

  List<GoalModel> get activeGoals =>
      goals.where((g) => g.status == GoalStatus.active).toList();
  List<GoalModel> get completedGoals =>
      goals.where((g) => g.status == GoalStatus.completed).toList();
  List<GoalModel> get overdueGoals =>
      goals.where((g) => g.isOverdue).toList();

  GoalsLoaded copyWith({List<GoalModel>? goals, bool? isAdding}) {
    return GoalsLoaded(
      goals: goals ?? this.goals,
      isAdding: isAdding ?? this.isAdding,
    );
  }

  @override
  List<Object> get props => [goals, isAdding];
}

class GoalsError extends GoalsState {
  final String message;
  const GoalsError({required this.message});
  @override List<Object> get props => [message];
}

class GoalAddSuccess extends GoalsState {
  final List<GoalModel> goals;
  const GoalAddSuccess({required this.goals});
  @override List<Object> get props => [goals];
}
