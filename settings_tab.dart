// lib/screens/tabs/settings_tab.dart
import 'package:flutter/material.dart';
import 'main.dart';
import 'session.dart';
import 'db_service.dart';
import 'admin_logic/admin_export.dart';
import 'admin_logic/admin_requests.dart';
import 'admin_logic/admin_users.dart';
import 'admin_logic/admin_rules.dart';
import 'admin_logic/admin_fees.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  void _openRules(BuildContext context) async {
    final text = await DbService.getRules();
    if (!context.mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => RulesScreen(rulesText: text)));
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = Session.isAdmin_;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Theme toggle ──────────────────────────────────────────────────
          Card(
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: themeNotifier,
              builder: (_, mode, __) => SwitchListTile(
                title: const Text('Light Theme'),
                subtitle: const Text('Toggle between dark and light mode'),
                value: mode == ThemeMode.light,
                onChanged: (v) =>
                    themeNotifier.value = v ? ThemeMode.light : ThemeMode.dark,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // ── Rules ─────────────────────────────────────────────────────────
          Card(
            child: ListTile(
              leading: const Icon(Icons.rule_outlined),
              title: const Text('Rules'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openRules(context),
            ),
          ),

          // ── Admin section ─────────────────────────────────────────────────
          if (isAdmin) ...[
            const SizedBox(height: 20),
            Text('Admin', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),

            Card(
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('ADMIN — Export History'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminExportScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.inbox_outlined),
                  title: const Text('ADMIN — Requests'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminRequestsScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.people_outline),
                  title: const Text('ADMIN — Users'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminUsersScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.rule),
                  title: const Text('ADMIN — Edit Rules'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminRulesScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.price_change_outlined),
                  title: const Text('ADMIN — Fee Multipliers'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminFeesScreen())),
                ),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Rules viewer (read-only for regular users) ─────────────────────────────
class RulesScreen extends StatelessWidget {
  final String rulesText;
  const RulesScreen({super.key, required this.rulesText});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rules')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Text(rulesText, style: const TextStyle(fontSize: 15, height: 1.6)),
      ),
    );
  }
}