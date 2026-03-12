// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'social_media_usage.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SocialMediaUsageAdapter extends TypeAdapter<SocialMediaUsage> {
  @override
  final int typeId = 2;

  @override
  SocialMediaUsage read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SocialMediaUsage(
      id: fields[0] as String,
      appName: fields[1] as String,
      durationMinutes: fields[2] as double,
      recordedAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SocialMediaUsage obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.appName)
      ..writeByte(2)
      ..write(obj.durationMinutes)
      ..writeByte(3)
      ..write(obj.recordedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SocialMediaUsageAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
