import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/event.dart';
import '../providers/event_provider.dart';

class EventFormScreen extends StatefulWidget {
  final EventProvider provider;
  final Event? existing;

  const EventFormScreen({super.key, required this.provider, this.existing});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  String _category = "shift";
  int _reminder = 10;

  late DateTime _start;
  late DateTime _end;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _titleCtrl.text = e.title;
      _category = e.category;
      _reminder = e.reminderMinutes;
      _start = e.start;
      _end = e.end;
    } else {
      final now = DateTime.now();
      _start = DateTime(now.year, now.month, now.day, now.hour + 1, 0);
      _end = _start.add(const Duration(hours: 1));
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange[300],
        title: Text(isEdit ? "Edit Event" : "New Event"),
        centerTitle: true,
        foregroundColor: Colors.white,
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                await widget.provider.deleteEvent(widget.existing!);
                if (context.mounted) Navigator.pop(context, true);
              },
            )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: "Title"),
                  validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _dateTimeField("Start", _start, (dt) => setState(() => _start = dt))),
                    const SizedBox(width: 10),
                    Expanded(child: _dateTimeField("End", _end, (dt) => setState(() => _end = dt))),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _category,
                  items: const [
                    DropdownMenuItem(value: "shift", child: Text("Shift")),
                    DropdownMenuItem(value: "school", child: Text("School")),
                    DropdownMenuItem(value: "personal", child: Text("Personal")),
                  ],
                  onChanged: (v) => setState(() => _category = v ?? "shift"),
                  decoration: const InputDecoration(labelText: "Category"),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _reminder,
                  items: const [
                    DropdownMenuItem(value: 0, child: Text("No reminder")),
                    DropdownMenuItem(value: 10, child: Text("10 min before")),
                    DropdownMenuItem(value: 30, child: Text("30 min before")),
                    DropdownMenuItem(value: 60, child: Text("1 hour before")),
                    DropdownMenuItem(value: 1440, child: Text("1 day before")),
                  ],
                  onChanged: (v) => setState(() => _reminder = v ?? 10),
                  decoration: const InputDecoration(labelText: "Reminder"),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  style: ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color?>(Colors.deepOrange[300])),
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text("Save"),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateTimeField(String label, DateTime value, ValueChanged<DateTime> onChange) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
        if (date == null) return;

        final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(value));
        if (time == null) return;

        onChange(DateTime(date.year, date.month, date.day, time.hour, time.minute));
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          "${value.year}-${value.month.toString().padLeft(2,'0')}-${value.day.toString().padLeft(2,'0')} "
          "${value.hour.toString().padLeft(2,'0')}:${value.minute.toString().padLeft(2,'0')}",
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_end.isAfter(_start)) {
      _toast("End time must be after start time.");
      return;
    }

    final id = widget.existing?.id ?? const Uuid().v4();
    final event = Event(
      id: id,
      title: _titleCtrl.text.trim(),
      start: _start,
      end: _end,
      category: _category,
      reminderMinutes: _reminder,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );

    final conflicts = widget.provider.findConflicts(event);
    if (conflicts.isNotEmpty) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Conflict detected"),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                const Text("This overlaps with:"),
                const SizedBox(height: 10),
                for (final c in conflicts.take(5))
                  Text("• ${c.title} (${_hm(c.start)}-${_hm(c.end)})"),
                if (conflicts.length > 5) Text("...and ${conflicts.length - 5} more"),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text("Save anyway")),
          ],
        ),
      );
      if (ok != true) return;
    }

    await widget.provider.saveEvent(event);
    if (mounted) Navigator.pop(context, true);
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _hm(DateTime dt) => "${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}";
}
