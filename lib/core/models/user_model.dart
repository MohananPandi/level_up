import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final int level;
  final int currentXp;
  final int totalXp;
  final DateTime createdAt;
  final String? avatar;
  final int goalsCompleted;
  final int totalGoals;
  final int streakDays;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.level,
    required this.currentXp,
    required this.totalXp,
    required this.createdAt,
    this.avatar,
    required this.goalsCompleted,
    required this.totalGoals,
    required this.streakDays,
  });

  int get maxXpForLevel => level * 1200;
  double get xpProgress => maxXpForLevel > 0 ? currentXp / maxXpForLevel : 0.0;
  int get xpToNextLevel => maxXpForLevel - currentXp;

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: data['name'] ?? 'Unknown Hero',
      email: data['email'] ?? '',
      level: data['level'] ?? 0,
      currentXp: data['currentXp'] ?? 0,
      totalXp: data['totalXp'] ?? 0,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      avatar: data['avatar'],
      goalsCompleted: data['goalsCompleted'] ?? 0,
      totalGoals: data['totalGoals'] ?? 0,
      streakDays: data['streakDays'] ?? 0,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> data, String id) {
    return UserModel(
      id: id,
      name: data['name'] ?? 'Unknown Hero',
      email: data['email'] ?? '',
      level: data['level'] ?? 0,
      currentXp: data['currentXp'] ?? 0,
      totalXp: data['totalXp'] ?? 0,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      avatar: data['avatar'],
      goalsCompleted: data['goalsCompleted'] ?? 0,
      totalGoals: data['totalGoals'] ?? 0,
      streakDays: data['streakDays'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'level': level,
      'currentXp': currentXp,
      'totalXp': totalXp,
      'createdAt': Timestamp.fromDate(createdAt),
      'avatar': avatar,
      'goalsCompleted': goalsCompleted,
      'totalGoals': totalGoals,
      'streakDays': streakDays,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    int? level,
    int? currentXp,
    int? totalXp,
    DateTime? createdAt,
    String? avatar,
    int? goalsCompleted,
    int? totalGoals,
    int? streakDays,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      level: level ?? this.level,
      currentXp: currentXp ?? this.currentXp,
      totalXp: totalXp ?? this.totalXp,
      createdAt: createdAt ?? this.createdAt,
      avatar: avatar ?? this.avatar,
      goalsCompleted: goalsCompleted ?? this.goalsCompleted,
      totalGoals: totalGoals ?? this.totalGoals,
      streakDays: streakDays ?? this.streakDays,
    );
  }

  @override
  List<Object?> get props => [
    id, name, email, level, currentXp, totalXp,
    createdAt, avatar, goalsCompleted, totalGoals, streakDays,
  ];
}
