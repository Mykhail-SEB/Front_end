// lib/screens/tabs/history_tab.dart
import 'package:flutter/material.dart';
import 'db_service.dart';
import 'session.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  List<Map<String, dynamic>>? _history;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final h = await DbService.getHistory(Session.userID!);
    setState(() => _history = h);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: _history == null
          ? const Center(child: CircularProgressIndicator())
          : _history!.isEmpty
              ? const Center(child: Text('No rental history yet.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _history!.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final e = _history![i];
                    return Card(
                      child: ListTile(
                        leading: _icon(e['Type']),
                        title: Text('${e['Type']} — ID ${e['OBJ_id']}'),
                        subtitle: Text('Started: ${e['starttime']}\n'
                            'Duration: ${e['renting time']}  |  Fee: ${e['fee']}'),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
    );
  }

  Icon _icon(String? type) {
    switch (type) {
      case 'Car':     return const Icon(Icons.directions_car,    color: Colors.blue);
      case 'Scooter': return const Icon(Icons.electric_scooter,  color: Colors.orange);
      case 'Bike':    return const Icon(Icons.two_wheeler,       color: Colors.green);
      default:        return const Icon(Icons.help_outline);
    }
  }
}
