import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:level_up/features/goals/presentation/bloc/goal_event.dart';
import 'package:level_up/features/goals/presentation/bloc/goal_state.dart';
import '../../../../core/models/goal_model.dart';
import '../../../../core/sevices/firebase_service.dart';


class GoalsBloc extends Bloc<GoalsEvent, GoalsState> {
  final FirebaseService _firebaseService;
  StreamSubscription<List<GoalModel>>? _goalsSubscription;

  GoalsBloc({required FirebaseService firebaseService})
      : _firebaseService = firebaseService,
        super(GoalsInitial()) {
    on<GoalsStartListening>(_onStartListening);
    on<GoalsUpdated>(_onGoalsUpdated);
    on<GoalsAddRequested>(_onAddRequested);
    on<GoalsCompleteRequested>(_onCompleteRequested);
    on<GoalsUpdateProgressRequested>(_onUpdateProgressRequested);
    on<GoalsDeleteRequested>(_onDeleteRequested);
    on<GoalsStopListening>(_onStopListening);
  }

  void _onStartListening(
      GoalsStartListening event, Emitter<GoalsState> emit) async {
    emit(GoalsLoading());
    await _goalsSubscription?.cancel();

    _goalsSubscription = _firebaseService
        .getGoalsStream(event.userId)
        .listen(
          (goals) => add(GoalsUpdated(goals: goals)),
      onError: (e) => add(GoalsUpdated(goals: [])),
    );
  }

  void _onGoalsUpdated(GoalsUpdated event, Emitter<GoalsState> emit) {
    final currentState = state;
    final isAdding = currentState is GoalsLoaded ? currentState.isAdding : false;
    emit(GoalsLoaded(goals: event.goals, isAdding: isAdding));
  }

  Future<void> _onAddRequested(
      GoalsAddRequested event, Emitter<GoalsState> emit) async {
    final currentState = state;
    if (currentState is GoalsLoaded) {
      emit(currentState.copyWith(isAdding: true));
    }

    try {
      final xpReward = _calculateXp(event.priority, event.category);
      final goal = GoalModel(
        id: '',
        title: event.title,
        description: event.description.trim(),
        category: event.category,
        priority: event.priority,
        status: GoalStatus.active,
        createdAt: DateTime.now(),
        targetDate: event.targetDate,
        progress: 0.0,
        xpReward: xpReward,
        userId: event.userId,
      );

      await _firebaseService.addGoal(goal);
      // Stream will auto-update the list
      if (currentState is GoalsLoaded) {
        emit(GoalAddSuccess(goals: currentState.goals));
      }
    } catch (e) {
      final currentState = state;
      if (currentState is GoalsLoaded) {
        emit(currentState.copyWith(isAdding: false));
      }
      emit(GoalsError(message: 'Failed to add goal: ${e.toString()}'));
    }
  }

  Future<void> _onCompleteRequested(
      GoalsCompleteRequested event, Emitter<GoalsState> emit) async {
    try {
      await _firebaseService.completeGoal(event.goal);
    } catch (e) {
      emit(GoalsError(message: 'Failed to complete goal'));
    }
  }

  Future<void> _onUpdateProgressRequested(
      GoalsUpdateProgressRequested event, Emitter<GoalsState> emit) async {
    try {
      await _firebaseService.updateGoalProgress(
        event.goalId,
        event.progress,
      );
    } catch (e) {
      emit(GoalsError(message: 'Failed to update progress'));
    }
  }

  Future<void> _onDeleteRequested(
      GoalsDeleteRequested event, Emitter<GoalsState> emit) async {
    try {
      await _firebaseService.deleteGoal(event.goalId, event.userId);
    } catch (e) {
      emit(GoalsError(message: 'Failed to delete goal'));
    }
  }

  void _onStopListening(GoalsStopListening event, Emitter<GoalsState> emit) {
    _goalsSubscription?.cancel();
  }

  int _calculateXp(GoalPriority priority, GoalCategory category) {
    int xp = 100;
    switch (priority) {
      case GoalPriority.low:    xp = 100;  break;
      case GoalPriority.medium: xp = 200;  break;
      case GoalPriority.high:   xp = 300;  break;
      case GoalPriority.urgent: xp = 400;  break;
    }
    switch (category) {
      case GoalCategory.health:
      case GoalCategory.learning: xp += 50;  break;
      case GoalCategory.career:
      case GoalCategory.finance:  xp += 100; break;
      default:                    xp += 25;  break;
    }
    return xp;
  }

  @override
  Future<void> close() {
    _goalsSubscription?.cancel();
    return super.close();
  }
}
