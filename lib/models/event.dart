import 'package:hive/hive.dart';


@HiveType(typeId: 1)
class Event extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final DateTime start;

  @HiveField(3)
  final DateTime end;

  @HiveField(4)
  final String category; // shift, school, personal

  @HiveField(5)
  final int reminderMinutes; // 0=none, 10,30,60,1440

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final bool isRecurring;

  @HiveField(8)
  final int repeatIntervalDays; //7 for weekly, 1 for daily, etc.

  @HiveField(9)
  final int repeatCount; 

  @HiveField(10)
  final String? parentId; 

  Event({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.category,
    required this.reminderMinutes,
    required this.createdAt,
    this.isRecurring = false,
    this.repeatIntervalDays = 7,
    this.repeatCount = 0,
    this.parentId,
  });

  Event copyWith({
    String? title,
    DateTime? start,
    DateTime? end,
    String? category,
    int? reminderMinutes,
  }) {
    return Event(
      id: id,
      title: title ?? this.title,
      start: start ?? this.start,
      end: end ?? this.end,
      category: category ?? this.category,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      createdAt: createdAt,
    );
  }
}

class EventAdapter extends TypeAdapter<Event> {
  @override
  final int typeId = 1;

  @override
  Event read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return Event(
      id: fields[0] as String,
      title: fields[1] as String,
      start: fields[2] as DateTime,
      end: fields[3] as DateTime,
      category: fields[4] as String,
      reminderMinutes: fields[5] as int,
      createdAt: fields[6] as DateTime,
      isRecurring: (fields[7] as bool?) ?? false,
      repeatIntervalDays: (fields[8] as int?) ?? 7,
      repeatCount: (fields[9] as int?) ?? 0,
      parentId: fields[10] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Event obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.start)
      ..writeByte(3)
      ..write(obj.end)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.reminderMinutes)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)..write(obj.isRecurring)
      ..writeByte(8)..write(obj.repeatIntervalDays)
      ..writeByte(9)..write(obj.repeatCount)
      ..writeByte(10)..write(obj.parentId);
  }
}
