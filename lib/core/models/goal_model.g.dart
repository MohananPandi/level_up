/// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:hive/hive.dart';

import 'goal_model.dart';


/// **************************************************************************
/// TypeAdapterGenerator
/// **************************************************************************


class GoalStatusAdapter extends TypeAdapter<GoalStatus> {
  @override
  final int typeId = 1;

  @override
  GoalStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:  return GoalStatus.active;
      case 1:  return GoalStatus.completed;
      case 2:  return GoalStatus.paused;
      case 3:  return GoalStatus.failed;
      default: return GoalStatus.active;
    }
  }

  @override
  void write(BinaryWriter writer, GoalStatus obj) {
    switch (obj) {
      case GoalStatus.active:    writer.writeByte(0); break;
      case GoalStatus.completed: writer.writeByte(1); break;
      case GoalStatus.paused:    writer.writeByte(2); break;
      case GoalStatus.failed:    writer.writeByte(3); break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is GoalStatusAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}

class GoalPriorityAdapter extends TypeAdapter<GoalPriority> {
  @override
  final int typeId = 2;

  @override
  GoalPriority read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:  return GoalPriority.low;
      case 1:  return GoalPriority.medium;
      case 2:  return GoalPriority.high;
      case 3:  return GoalPriority.urgent;
      default: return GoalPriority.medium;
    }
  }

  @override
  void write(BinaryWriter writer, GoalPriority obj) {
    switch (obj) {
      case GoalPriority.low:    writer.writeByte(0); break;
      case GoalPriority.medium: writer.writeByte(1); break;
      case GoalPriority.high:   writer.writeByte(2); break;
      case GoalPriority.urgent: writer.writeByte(3); break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is GoalPriorityAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}

class GoalCategoryAdapter extends TypeAdapter<GoalCategory> {
  @override
  final int typeId = 3;

  @override
  GoalCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:  return GoalCategory.health;
      case 1:  return GoalCategory.career;
      case 2:  return GoalCategory.finance;
      case 3:  return GoalCategory.learning;
      case 4:  return GoalCategory.personal;
      default: return GoalCategory.personal;
    }
  }

  @override
  void write(BinaryWriter writer, GoalCategory obj) {
    switch (obj) {
      case GoalCategory.health:   writer.writeByte(0); break;
      case GoalCategory.career:   writer.writeByte(1); break;
      case GoalCategory.finance:  writer.writeByte(2); break;
      case GoalCategory.learning: writer.writeByte(3); break;
      case GoalCategory.personal: writer.writeByte(4); break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is GoalCategoryAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}

class GoalModelAdapter extends TypeAdapter<GoalModel> {
  @override
  final int typeId = 4;

  @override
  GoalModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GoalModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      category: fields[3] as GoalCategory,
      priority: fields[4] as GoalPriority,
      status: fields[5] as GoalStatus,
      createdAt: fields[6] as DateTime,
      targetDate: fields[7] as DateTime,
      completedAt: fields[8] as DateTime?,
      progress: fields[9] as double,
      xpReward: fields[10] as int,
      userId: fields[11] as String,
    );
  }

  @override
  void write(BinaryWriter writer, GoalModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.priority)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.targetDate)
      ..writeByte(8)
      ..write(obj.completedAt)
      ..writeByte(9)
      ..write(obj.progress)
      ..writeByte(10)
      ..write(obj.xpReward)
      ..writeByte(11)
      ..write(obj.userId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is GoalModelAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}
