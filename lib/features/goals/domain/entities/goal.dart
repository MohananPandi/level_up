import 'package:equatable/equatable.dart';

class Goal extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String description;
  final GoalPriority priority;
  final GoalCategory category;
  final DateTime targetDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isCompleted;
  final double progress;
  final List<String> tags;

  const Goal({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.priority,
    required this.category,
    required this.targetDate,
    required this.createdAt,
    required this.updatedAt,
    required this.isCompleted,
    required this.progress,
    required this.tags,
  });

  Goal copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    GoalPriority? priority,
    GoalCategory? category,
    DateTime? targetDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isCompleted,
    double? progress,
    List<String>? tags,
  }) {
    return Goal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      targetDate: targetDate ?? this.targetDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isCompleted: isCompleted ?? this.isCompleted,
      progress: progress ?? this.progress,
      tags: tags ?? this.tags,
    );
  }

  @override
  List<Object?> get props => [
    id, userId, title, description, priority, category,
    targetDate, createdAt, updatedAt, isCompleted, progress, tags,
  ];
}

enum GoalPriority { low, medium, high, urgent }

enum GoalCategory {
  personal,
  career,
  health,
  finance,
  education,
  relationship,
  hobby,
  other,
}
