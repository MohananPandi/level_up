import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import '../../features/goals/domain/entities/goal.dart' as entity;
enum GoalStatus { active, completed, paused, failed }

enum GoalPriority { low, medium, high, urgent }

enum GoalCategory { health, career, finance, learning, personal }

extension GoalCategoryExt on GoalCategory {
  String get icon {
    switch (this) {
      case GoalCategory.health:   return 'H';
      case GoalCategory.career:   return 'C';
      case GoalCategory.finance:  return 'F';
      case GoalCategory.learning: return 'L';
      case GoalCategory.personal: return 'P';
    }
  }

  String get name {
    switch (this) {
      case GoalCategory.health:   return 'Health';
      case GoalCategory.career:   return 'Career';
      case GoalCategory.finance:  return 'Finance';
      case GoalCategory.learning: return 'Learning';
      case GoalCategory.personal: return 'Personal';
    }
  }
}

extension GoalPriorityExt on GoalPriority {
  String get name {
    switch (this) {
      case GoalPriority.low:    return 'Low';
      case GoalPriority.medium: return 'Medium';
      case GoalPriority.high:   return 'High';
      case GoalPriority.urgent: return 'Urgent';
    }
  }
}

extension GoalStatusExt on GoalStatus {
  String get name {
    switch (this) {
      case GoalStatus.active:    return 'Active';
      case GoalStatus.completed: return 'Completed';
      case GoalStatus.paused:    return 'Paused';
      case GoalStatus.failed:    return 'Failed';
    }
  }
}

class GoalModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final GoalCategory category;
  final GoalPriority priority;
  final GoalStatus status;
  final DateTime createdAt;
  final DateTime targetDate;
  final DateTime? completedAt;
  final double progress;
  final int xpReward;
  final String userId;

  const GoalModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.targetDate,
    this.completedAt,
    required this.progress,
    required this.xpReward,
    required this.userId,
  });

  int get daysLeft {
    final now = DateTime.now();
    if (targetDate.isBefore(now)) return 0;
    return targetDate.difference(now).inDays;
  }

  bool get isOverdue =>
      DateTime.now().isAfter(targetDate) && status != GoalStatus.completed;

  factory GoalModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GoalModel(
      id: data['id'] ?? '',
      title: data['title']?? '',
      description: data['description'] ?? '',
      category: GoalCategory.values[data['category'] ?? 0],
      priority: GoalPriority.values[data['priority'] ?? 1],
      status: GoalStatus.values[data['status'] ?? 0],
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      targetDate: data['targetDate'] != null
          ? (data['targetDate'] as Timestamp).toDate()
          : DateTime.now().add(const Duration(days: 30)),
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      progress: (data['progress'] ?? 0.0).toDouble(),
      xpReward: data['xpReward'] ?? 100,
      userId: data['userId'] ?? '',
    );
  }

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    return GoalModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: GoalCategory.values[json['category'] ?? 0],
      priority: GoalPriority.values[json['priority'] ?? 1],
      status: GoalStatus.values[json['status'] ?? 0],
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.parse(json['createdAt']),
      targetDate: json['targetDate'] is Timestamp
          ? (json['targetDate'] as Timestamp).toDate()
          : DateTime.parse(json['targetDate']),
      completedAt: json['completedAt'] != null
          ? (json['completedAt'] is Timestamp
          ? (json['completedAt'] as Timestamp).toDate()
          : DateTime.parse(json['completedAt']))
          : null,
      progress: (json['progress'] ?? 0).toDouble(),
      xpReward: json['xpReward'] ?? 100,
      userId: json['userId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.index,
      'priority': priority.index,
      'status': status.index,
      'createdAt': Timestamp.fromDate(createdAt),
      'targetDate': Timestamp.fromDate(targetDate),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'progress': progress,
      'xpReward': xpReward,
      'userId': userId,
    };
  }

  GoalModel copyWith({
    String? id,
    String? title,
    String? description,
    GoalCategory? category,
    GoalPriority? priority,
    GoalStatus? status,
    DateTime? createdAt,
    DateTime? targetDate,
    DateTime? completedAt,
    double? progress,
    int? xpReward,
    String? userId,
  }) {
    return GoalModel(
      id: id ?? this.id,
      title:title?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      targetDate: targetDate ?? this.targetDate,
      completedAt: completedAt ?? this.completedAt,
      progress: progress ?? this.progress,
      xpReward: xpReward ?? this.xpReward,
      userId: userId ?? this.userId,
    );
  }
  entity.Goal toEntity() {
    return entity.Goal(
      id: id,
      userId: userId,
      title: title,
      description: description,

      category: _mapCategory(category),
      priority: _mapPriority(priority),

      targetDate: targetDate,
      progress: progress,
      isCompleted: status == GoalStatus.completed,

      createdAt: createdAt,
      updatedAt: createdAt,
      tags: const [],
    );
  }
  entity.GoalCategory _mapCategory(GoalCategory category) {
    switch (category) {
      case GoalCategory.health:
        return entity.GoalCategory.health;
      case GoalCategory.career:
        return entity.GoalCategory.career;
      case GoalCategory.finance:
        return entity.GoalCategory.finance;
      case GoalCategory.learning:
        return entity.GoalCategory.education;
      case GoalCategory.personal:
        return entity.GoalCategory.personal;
    }
  }

  entity.GoalPriority _mapPriority(GoalPriority priority) {
    switch (priority) {
      case GoalPriority.low:
        return entity.GoalPriority.low;
      case GoalPriority.medium:
        return entity.GoalPriority.medium;
      case GoalPriority.high:
        return entity.GoalPriority.high;
      case GoalPriority.urgent:
        return entity.GoalPriority.urgent;
    }
  }
  @override
  List<Object?> get props => [
    id, title, description, category, priority, status,
    createdAt, targetDate, completedAt, progress, xpReward, userId,
  ];
}
