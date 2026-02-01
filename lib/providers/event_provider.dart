import 'package:flutter/foundation.dart';
import '../models/event.dart';
import '../services/hive_service.dart';
import '../services/notification_service.dart';

class EventProvider extends ChangeNotifier {
  List<Event> _events = [];

  List<Event> get events => List.unmodifiable(_events);

  void load() {
    _events = HiveService.getAllEvents();
    notifyListeners();
  }

  List<Event> eventsForDay(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    return _events
        .where((e) => e.start.isBefore(end) && e.end.isAfter(start))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }
  List<Event> search(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return [];
  return _events.where((e) {
    return e.title.toLowerCase().contains(q) ||
        e.category.toLowerCase().contains(q);
  }).toList()
    ..sort((a, b) => a.start.compareTo(b.start));
}


  List<Event> findConflicts(Event newEvent) {
    return _events.where((e) {
      if (e.id == newEvent.id) return false;
      final overlap = newEvent.start.isBefore(e.end) && newEvent.end.isAfter(e.start);
      return overlap;
    }).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  Future<void> saveEvent(Event e) async {
    await HiveService.upsertEvent(e);
    await NotificationService.cancelForEvent(e.id);
    await NotificationService.scheduleReminder(
      eventId: e.id,
      title: e.title,
      start: e.start,
      reminderMinutes: e.reminderMinutes,
    );
    load();
  }

  Future<void> deleteEvent(Event e) async {
    await HiveService.deleteEvent(e.id);
    await NotificationService.cancelForEvent(e.id);
    load();
  }
  Future<void> saveEventWithRepeats(Event base, {required bool includeRepeats}) async {
  await saveEvent(base);

  if (!includeRepeats || !base.isRecurring || base.repeatCount <= 0) return;

  final parent = base.parentId ?? base.id;

  for (int i = 1; i <= base.repeatCount; i++) {
    final delta = Duration(days: base.repeatIntervalDays * i);
    final generated = Event(
      id: "${parent}_$i",
      title: base.title,
      start: base.start.add(delta),
      end: base.end.add(delta),
      category: base.category,
      reminderMinutes: base.reminderMinutes,
      createdAt: DateTime.now(),
      isRecurring: false, 
      repeatIntervalDays: 7,
      repeatCount: 0,
      parentId: parent,
    );

    // If conflict exists, still save (shifts often overlap in edge cases),
    // but you can change this to skip or warn.
    await saveEvent(generated);
  }
}
}