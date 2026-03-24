import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/goal_model.dart';

abstract class GoalsRemoteDataSource {
  Stream<List<GoalModel>> getGoalsStream(String userId);
  Future<void> addGoal(GoalModel goal);
  Future<void> updateGoal(GoalModel goal);
  Future<void> deleteGoal(String goalId, String userId);
  Future<void> completeGoal(GoalModel goal);
  Future<void> updateGoalProgress(String goalId, double progress);
}

class GoalsRemoteDataSourceImpl implements GoalsRemoteDataSource {
  final FirebaseFirestore _firestore;

  GoalsRemoteDataSourceImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  @override
  Stream<List<GoalModel>> getGoalsStream(String userId) {
    try {
      return _firestore
          .collection('goals')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => GoalModel.fromFirestore(doc))
            .toList();
      });
    } catch (e) {
      throw ServerException('Failed to stream goals: ${e.toString()}');
    }
  }

  @override
  Future<void> addGoal(GoalModel goal) async {
    try {
      await _firestore.collection('goals').add(goal.toJson());

      await _firestore
          .collection('users')
          .doc(goal.userId)
          .update({'totalGoals': FieldValue.increment(1)});
    } catch (e) {
      throw ServerException('Failed to add goal: ${e.toString()}');
    }
  }

  @override
  Future<void> updateGoal(GoalModel goal) async {
    try {
      await _firestore
          .collection('goals')
          .doc(goal.id)
          .update(goal.toJson());
    } catch (e) {
      throw ServerException('Failed to update goal: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteGoal(String goalId, String userId) async {
    try {
      await _firestore.collection('goals').doc(goalId).delete();
      await _firestore
          .collection('users')
          .doc(userId)
          .update({'totalGoals': FieldValue.increment(-1)});
    } catch (e) {
      throw ServerException('Failed to delete goal: ${e.toString()}');
    }
  }

  @override
  Future<void> completeGoal(GoalModel goal) async {
    try {
      await _firestore.collection('goals').doc(goal.id).update({
        'status': GoalStatus.completed.index,
        'progress': 1.0,
        'completedAt': Timestamp.now(),
      });

      // Fetch user to calculate new XP & level
      final userDoc = await _firestore
          .collection('users')
          .doc(goal.userId)
          .get();

      if (!userDoc.exists) return;

      final data       = userDoc.data()!;
      final currentXp  = (data['currentXp'] ?? 0) as int;
      final totalXp    = (data['totalXp'] ?? 0) as int;
      final level      = (data['level'] ?? 1) as int;

      final newTotalXp  = totalXp + goal.xpReward;
      final newLevel    = (newTotalXp / 1200).floor() + 1;
      final maxXp       = newLevel * 1200;
      final newCurrentXp = newTotalXp % maxXp;

      await _firestore.collection('users').doc(goal.userId).update({
        'totalXp':        newTotalXp,
        'currentXp':      newCurrentXp,
        'level':          newLevel,
        'goalsCompleted': FieldValue.increment(1),
      });
    } catch (e) {
      throw ServerException('Failed to complete goal: ${e.toString()}');
    }
  }

  @override
  Future<void> updateGoalProgress(String goalId, double progress) async {
    try {
      await _firestore
          .collection('goals')
          .doc(goalId)
          .update({'progress': progress});
    } catch (e) {
      throw ServerException('Failed to update progress: ${e.toString()}');
    }
  }
}

class ServerException implements Exception {
  final String message;
  const ServerException(this.message);

  @override
  String toString() => 'ServerException: $message';
}
