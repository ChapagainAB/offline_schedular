import 'package:flutter/material.dart';
import '../providers/event_provider.dart';
import '../widgets/event_tile.dart';
import '../widgets/monthly_calendar.dart';
import 'event_form_screen.dart';

class SchedulesScreen extends StatefulWidget {
  final EventProvider provider;
  const SchedulesScreen({super.key, required this.provider});

  @override
  State<SchedulesScreen> createState() => _SchedulesScreenState();
}

class _SchedulesScreenState extends State<SchedulesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  DateTime _weekStart = _startOfWeek(DateTime.now());

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: "Weekly"),
            Tab(text: "Monthly"),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tab,
            children: [
              _weeklyView(context),
              MonthlyCalendar(
                provider: widget.provider,
                onTapDay: (day) {
                  final list = widget.provider.eventsForDay(day);
                  showModalBottomSheet(
                    context: context,
                    showDragHandle: true,
                    builder: (_) => ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        Text(
                          "${day.year}-${day.month.toString().padLeft(2,'0')}-${day.day.toString().padLeft(2,'0')}",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        if (list.isEmpty) const Text("No events."),
                        for (final e in list)
                          EventTile(
                            event: e,
                            onTap: () async {
                              Navigator.pop(context);
                              final changed = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      EventFormScreen(provider: widget.provider, existing: e),
                                ),
                              );
                              if (changed == true) setState(() => widget.provider.load());
                            },
                          )
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _weeklyView(BuildContext context) {
    final days = List.generate(7, (i) => _weekStart.add(Duration(days: i)));

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _weekStart = _weekStart.subtract(const Duration(days: 7))),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Center(
                child: Text(
                  "Week of ${_weekStart.year}-${_weekStart.month.toString().padLeft(2,'0')}-${_weekStart.day.toString().padLeft(2,'0')}",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _weekStart = _weekStart.add(const Duration(days: 7))),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final d in days) ...[
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: _isSameDay(d, DateTime.now()) ? Colors.deepOrange[100] : Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isSameDay(d, DateTime.now()) ? Colors.deepOrange : Colors.grey[300]!,
                width: _isSameDay(d, DateTime.now()) ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _getDayName(d),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _isSameDay(d, DateTime.now()) ? Colors.deepOrange[700] : Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${d.month}/${d.day}/${d.year}",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(height: 1),
                const SizedBox(height: 8),
                ..._dayTiles(context, d),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  List<Widget> _dayTiles(BuildContext context, DateTime day) {
    final list = widget.provider.eventsForDay(day);
    if (list.isEmpty) return [const Text("—", style: TextStyle(color: Colors.grey))];

    return list
        .map(
          (e) => EventTile(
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
        )
        .toList();
  }

  static DateTime _startOfWeek(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    // Monday start
    final diff = (d.weekday + 6) % 7;
    return d.subtract(Duration(days: diff));
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _getDayName(DateTime date) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[(date.weekday + 6) % 7];
  }
}
