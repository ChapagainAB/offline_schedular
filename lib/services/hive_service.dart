import 'package:hive/hive.dart';
import '../models/event.dart';

class HiveService {
  static const String eventsBoxName = 'eventsBox';

  static Future<void> init() async {
    Hive.registerAdapter(EventAdapter());
    await Hive.openBox<Event>(eventsBoxName);
  }

  static Box<Event> get eventsBox => Hive.box<Event>(eventsBoxName);

  static List<Event> getAllEvents() {
    final list = eventsBox.values.toList();
    list.sort((a, b) => a.start.compareTo(b.start));
    return list;
  }

  static Future<void> upsertEvent(Event e) async {
    await eventsBox.put(e.id, e);
  }

  static Future<void> deleteEvent(String id) async {
    await eventsBox.delete(id);
  }
}
