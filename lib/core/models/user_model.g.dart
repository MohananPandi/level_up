/// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:hive/hive.dart';
import 'package:level_up/core/models/user_model.dart';

/// **************************************************************************
/// TypeAdapterGenerator
/// **************************************************************************



class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      id: fields[0] as String,
      name: fields[1] as String,
      email: fields[2] as String,
      level: fields[3] as int,
      currentXp: fields[4] as int,
      totalXp: fields[5] as int,
      createdAt: fields[6] as DateTime,
      avatar: fields[7] as String?,
      goalsCompleted:fields [8] as int,
      totalGoals: fields [9] as int,
      streakDays: fields [10] as int,
    );

  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.level)
      ..writeByte(4)
      ..write(obj.currentXp)
      ..writeByte(5)
      ..write(obj.totalXp)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.avatar)
      ..writeByte(8)
      ..write(obj.goalsCompleted)
      ..writeByte(9)
      ..write(obj.totalGoals)
      ..writeByte(10)
      ..write(obj.streakDays);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is UserModelAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}
