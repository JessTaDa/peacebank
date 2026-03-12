// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'peace_bank.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PeaceBankModelAdapter extends TypeAdapter<PeaceBankModel> {
  @override
  final int typeId = 0;

  @override
  PeaceBankModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PeaceBankModel(
      balanceMinutes: fields[0] as double,
      lifetimeMeditatedMinutes: fields[1] as double,
      lifetimeUsedMinutes: fields[2] as double,
      lastUpdated: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, PeaceBankModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.balanceMinutes)
      ..writeByte(1)
      ..write(obj.lifetimeMeditatedMinutes)
      ..writeByte(2)
      ..write(obj.lifetimeUsedMinutes)
      ..writeByte(3)
      ..write(obj.lastUpdated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PeaceBankModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
