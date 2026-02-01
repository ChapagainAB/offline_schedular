import 'package:flutter/material.dart';
import '../providers/event_provider.dart';
import '../widgets/event_tile.dart';
import 'event_form_screen.dart';

class EventSearchDelegate extends SearchDelegate {
  final EventProvider provider;
  EventSearchDelegate(this.provider);

  @override
  String get searchFieldLabel => "Search events";

  @override
  List<Widget>? buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ""),
      ];

  @override
  Widget? buildLeading(BuildContext context) =>
      IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));

  @override
  Widget buildResults(BuildContext context) {
    final results = provider.search(query);
    if (results.isEmpty) return const Center(child: Text("No matches."));

    return ListView(
      padding: const EdgeInsets.all(12),
      children: results.map((e) {
        return EventTile(
          event: e,
          onTap: () async {
            final changed = await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (_) => EventFormScreen(provider: provider, existing: e)),
            );
            if (changed == true) provider.load();
          },
        );
      }).toList(),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    // same as results (simple)
    return buildResults(context);
  }
}
