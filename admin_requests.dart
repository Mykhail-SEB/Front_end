// lib/admin_logic/admin_requests_screen.dart
import 'package:flutter/material.dart';
import '/../db_service.dart';

class AdminRequestsScreen extends StatefulWidget {
  const AdminRequestsScreen({super.key});
  @override
  State<AdminRequestsScreen> createState() => _AdminRequestsScreenState();
}

class _AdminRequestsScreenState extends State<AdminRequestsScreen> {
  List<Map<String, dynamic>>? _requests;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final r = await DbService.getPendingRequests();
    setState(() => _requests = r);
  }

  Future<void> _respond(int userId, int value) async {
    await DbService.setCanUseApp(userId, value);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(value == 1 ? 'Request accepted.' : 'Request declined.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ADMIN — Requests')),
      body: _requests == null
          ? const Center(child: CircularProgressIndicator())
          : _requests!.isEmpty
              ? const Center(child: Text('No pending requests.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _requests!.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final r = _requests![i];
                    return Card(
                      child: ListTile(
                        title: Text('${r['Name']} ${r['Surname']}'),
                        subtitle: Text('User ID: ${r['UserID']}  •  ${r['RequestedAt']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.check, color: Colors.green),
                              tooltip: 'Accept',
                              onPressed: () => _respond(r['UserID'], 1),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              tooltip: 'Decline',
                              onPressed: () => _respond(r['UserID'], 0),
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