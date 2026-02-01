import 'package:flutter/material.dart';
import 'package:offline_schedular/screens/event_search_delegate.dart';
import '../providers/event_provider.dart';
import 'home_screen.dart';
import 'schedules_screen.dart';
import 'event_form_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;
  final provider = EventProvider();

  @override
  void initState() {
    super.initState();
    provider.load();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(provider: provider),
      SchedulesScreen(provider: provider),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange[300],
  title: Text(_index == 0 ? "Today" : "Schedules"),
  centerTitle: true,
  titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
  actions: [
    
    IconButton(
      icon: const Icon(Icons.search),
      onPressed: () async {
        await showSearch(
          context: context,
          delegate: EventSearchDelegate(provider),
        );
      },
    ),
  ],
),

      body: pages[_index],
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final changed = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => EventFormScreen(provider: provider),
            ),
          );
          if (changed == true) provider.load();
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.deepOrange[300],
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today), label: "Today"),
          NavigationDestination(icon: Icon(Icons.calendar_month), label: "Schedules"),
        ],
      ),
    );
  }
}
