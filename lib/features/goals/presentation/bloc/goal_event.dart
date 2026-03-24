import 'package:equatable/equatable.dart';
import '../../../../core/models/goal_model.dart';

abstract class GoalsEvent extends Equatable {
  const GoalsEvent();
  @override List<Object?> get props => [];
}

class GoalsStartListening extends GoalsEvent {
  final String userId;
  const GoalsStartListening({required this.userId});
  @override List<Object> get props => [userId];
}

class GoalsUpdated extends GoalsEvent {
  final List<GoalModel> goals;
  const GoalsUpdated({required this.goals});
  @override List<Object> get props => [goals];
}

class GoalsAddRequested extends GoalsEvent {
  final String title;
  final String description;
  final GoalCategory category;
  final GoalPriority priority;
  final DateTime targetDate;
  final String userId;

  const GoalsAddRequested({
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.targetDate,
    required this.userId,
  });

  @override
  List<Object> get props =>
      [title, description, category, priority, targetDate, userId];
}

class GoalsCompleteRequested extends GoalsEvent {
  final GoalModel goal;
  const GoalsCompleteRequested({required this.goal});
  @override List<Object> get props => [goal];
}

class GoalsUpdateProgressRequested extends GoalsEvent {
  final String goalId;
  final double progress;
  const GoalsUpdateProgressRequested({
    required this.goalId,
    required this.progress,
  });
  @override List<Object> get props => [goalId, progress];
}

class GoalsDeleteRequested extends GoalsEvent {
  final String goalId;
  final String userId;
  const GoalsDeleteRequested({required this.goalId, required this.userId});
  @override List<Object> get props => [goalId, userId];
}

class GoalsStopListening extends GoalsEvent {}
