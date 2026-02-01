import 'package:flutter/material.dart';
import '../models/event.dart';

class EventTile extends StatelessWidget {
  final Event event;
  final VoidCallback? onTap;
  const EventTile({super.key, required this.event, this.onTap});

  @override
  Widget build(BuildContext context) {
    final time = "${_hm(event.start)} - ${_hm(event.end)}";
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(event.title),
        subtitle: Text("$time • ${event.category}"),
        trailing: event.reminderMinutes > 0
            ? const Icon(Icons.notifications_active, size: 18)
            : const Icon(Icons.notifications_off, size: 18),
      ),
    );
  }

  String _hm(DateTime dt) => "${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}";
}
