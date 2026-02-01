import 'package:flutter/material.dart';
import '../providers/event_provider.dart';
import '../widgets/event_tile.dart';
import 'event_form_screen.dart';

class HomeScreen extends StatefulWidget {
  final EventProvider provider;
  const HomeScreen({super.key, required this.provider});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _day = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final events = widget.provider.eventsForDay(_day);

    return RefreshIndicator(
      onRefresh: () async => widget.provider.load(),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _day = _day.subtract(const Duration(days: 1))),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    "${_day.year}-${_day.month.toString().padLeft(2,'0')}-${_day.day.toString().padLeft(2,'0')}",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _day = _day.add(const Duration(days: 1))),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (events.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 30),
              child: Center(child: Text("No events for this day.")),
            ),
          for (final e in events)
            EventTile(
              event: e,
              onTap: () async {
                final changed = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventFormScreen(provider: widget.provider, existing: e),
                  ),
                );
                if (changed == true) setState(() => widget.provider.load());
              },
            ),
        ],
      ),
    );
  }
}
