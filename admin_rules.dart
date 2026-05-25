// lib/admin_logic/admin_rules_screen.dart
//
// Shared by:
//   - SettingsTab  (regular users see read-only RulesScreen)
//   - Settings admin area — admins see AdminRulesScreen with editable text

import 'package:flutter/material.dart';
import '/../db_service.dart';
import '/../session.dart';

/// Full-screen rules editor for admins.
class AdminRulesScreen extends StatefulWidget {
  const AdminRulesScreen({super.key});
  @override
  State<AdminRulesScreen> createState() => _AdminRulesScreenState();
}

class _AdminRulesScreenState extends State<AdminRulesScreen> {
  late final TextEditingController _ctrl;
  bool _loading = true;
  bool _saving  = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController();
    _load();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _load() async {
    final text = await DbService.getRules();
    _ctrl.text = text;
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await DbService.setRules(_ctrl.text);
    setState(() => _saving = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rules saved.')));
    Navigator.of(context).pop();
  }

  void _discard() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ADMIN — Edit Rules'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _discard,
            child: const Text('Discard'),
          ),
          const SizedBox(width: 8),
          _saving
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Center(child: SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))))
              : TextButton(
                  onPressed: _save,
                  child: const Text('Save',
                      style: TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _ctrl,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: 'Enter rules text here…',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
    );
  }
}