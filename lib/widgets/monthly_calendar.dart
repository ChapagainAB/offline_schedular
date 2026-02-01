import 'package:flutter/material.dart';
import '../providers/event_provider.dart';

class MonthlyCalendar extends StatefulWidget {
  final EventProvider provider;
  final void Function(DateTime day) onTapDay;

  const MonthlyCalendar({
    super.key,
    required this.provider,
    required this.onTapDay,
  });

  @override
  State<MonthlyCalendar> createState() => _MonthlyCalendarState();
}

class _MonthlyCalendarState extends State<MonthlyCalendar> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final startOffset = (first.weekday + 6) % 7; // Monday=0

    final cells = <Widget>[];
    for (int i = 0; i < startOffset; i++) {
      cells.add(const SizedBox.shrink());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_month.year, _month.month, day);
      final hasEvents = widget.provider.eventsForDay(date).isNotEmpty;
      final isToday = _isSameDay(date, DateTime.now());

      cells.add(
        GestureDetector(
          onTap: () => widget.onTapDay(date),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(width: 0.5),
              color: isToday ? Colors.deepOrange[300] : Colors.white,
            ),
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "$day",
                  style: TextStyle(
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    fontSize: isToday ? 16 : 12,
                    color: isToday ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 6),
                if (hasEvents)
                  const Icon(Icons.circle, size: 8)
                else
                  const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    "${_month.year}-${_month.month.toString().padLeft(2,'0')}",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
  
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text("Mon"), Text("Tue"), Text("Wed"), Text("Thu"), Text("Fri"), Text("Sat"), Text("Sun"),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.count(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 0.95,
              children: cells,
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
