// lib/admin_logic/admin_users_screen.dart
import 'package:flutter/material.dart';
import '/../db_service.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<Map<String, dynamic>>? _users;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final u = await DbService.getAllUsers();
    setState(() => _users = u);
  }

  Future<void> _toggleBan(int userId, int current) async {
    await DbService.setBanned(userId, current == 1 ? 0 : 1);
    await _load();
  }

  void _viewHistory(BuildContext context, int userId, String name) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _UserHistoryScreen(userId: userId, name: name)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ADMIN — Users')),
      body: _users == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _users!.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final u   = _users![i];
                final ban = u['IsBanned'] as int;
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: ban == 1 ? Colors.red.shade800 : null,
                      child: Text(
                        (u['Name'] as String).isNotEmpty
                            ? (u['Name'] as String)[0]
                            : '?',
                      ),
                    ),
                    title: Text('${u['Name']} ${u['Surname']}'),
                    subtitle: Text(
                      'ID: ${u['UserID']}  •  '
                      'Balance: ${(u['Balance'] as double).toStringAsFixed(2)}  •  '
                      '${ban == 1 ? "BANNED" : "Active"}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            ban == 1 ? Icons.lock_open : Icons.block,
                            color: ban == 1 ? Colors.green : Colors.red,
                          ),
                          tooltip: ban == 1 ? 'Unban' : 'Ban',
                          onPressed: () => _toggleBan(u['UserID'], ban),
                        ),
                        IconButton(
                          icon: const Icon(Icons.history),
                          tooltip: 'View history',
                          onPressed: () => _viewHistory(
                              context, u['UserID'], '${u['Name']} ${u['Surname']}'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ── Per-user history viewer ───────────────────────────────────────────────────
class _UserHistoryScreen extends StatefulWidget {
  final int userId;
  final String name;
  const _UserHistoryScreen({required this.userId, required this.name});
  @override
  State<_UserHistoryScreen> createState() => _UserHistoryScreenState();
}

class _UserHistoryScreenState extends State<_UserHistoryScreen> {
  List<Map<String, dynamic>>? _history;

  @override
  void initState() {
    super.initState();
    DbService.getHistory(widget.userId).then((h) => setState(() => _history = h));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('History — ${widget.name}')),
      body: _history == null
          ? const Center(child: CircularProgressIndicator())
          : _history!.isEmpty
              ? const Center(child: Text('No rental history for this user.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _history!.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final e = _history![i];
                    return Card(
                      child: ListTile(
                        title: Text('${e['Type']} — Vehicle ${e['OBJ_id']}'),
                        subtitle: Text(
                          'Started: ${e['starttime']}\n'
                          'Duration: ${e['renting time']}  |  Fee: ${e['fee']}'),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
    );
  }
}