import 'package:dartz/dartz.dart';
import 'package:level_up/features/goals/data/datasources/goals_local_data_source.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/models/goal_model.dart';
import '../datasources/goals_remote_data_source.dart' hide ServerException;

abstract class GoalsRepository {
  Stream<List<GoalModel>> getGoalsStream(String userId);

  Future<Either<Failure, void>> addGoal(GoalModel goal);

  Future<Either<Failure, void>> updateGoal(GoalModel goal);

  Future<Either<Failure, void>> deleteGoal(
      String goalId, String userId);

  Future<Either<Failure, void>> completeGoal(GoalModel goal);

  Future<Either<Failure, void>> updateGoalProgress(
      String goalId, double progress);
}

class GoalsRepositoryImpl implements GoalsRepository {
  final GoalsRemoteDataSource remoteDataSource;
  final GoalsLocalDataSource localDataSource;

  GoalsRepositoryImpl({required this.remoteDataSource, required this. localDataSource});

  @override
  Stream<List<GoalModel>> getGoalsStream(String userId) {
    return remoteDataSource.getGoalsStream(userId);
  }

  @override
  Future<Either<Failure, void>> addGoal(GoalModel goal) async {
    try {
      await remoteDataSource.addGoal(goal);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to add goal: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updateGoal(GoalModel goal) async {
    try {
      await remoteDataSource.updateGoal(goal);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to update goal'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteGoal(
      String goalId, String userId) async {
    try {
      await remoteDataSource.deleteGoal(goalId, userId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to delete goal'));
    }
  }

  @override
  Future<Either<Failure, void>> completeGoal(GoalModel goal) async {
    try {
      await remoteDataSource.completeGoal(goal);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to complete goal'));
    }
  }

  @override
  Future<Either<Failure, void>> updateGoalProgress(
      String goalId, double progress) async {
    try {
      await remoteDataSource.updateGoalProgress(goalId, progress);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to update progress'));
    }
  }
}
