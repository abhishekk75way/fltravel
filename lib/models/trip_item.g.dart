// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TripItemAdapter extends TypeAdapter<TripItem> {
  @override
  final int typeId = 2;

  @override
  TripItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TripItem(
      id: fields[0] as String,
      tripId: fields[1] as String,
      title: fields[2] as String,
      date: fields[3] as DateTime,
      time: fields[4] as String,
      location: fields[5] as String,
      details: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, TripItem obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.tripId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.time)
      ..writeByte(5)
      ..write(obj.location)
      ..writeByte(6)
      ..write(obj.details);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TripItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
