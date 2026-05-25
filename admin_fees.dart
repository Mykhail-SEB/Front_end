// lib/admin_logic/admin_fees_screen.dart
//
// Multipliers add linearly:  finalMult = (timeMult - 1) + (locationMult - 1) + (usageMult - 1) + 1
// Example: 1.2 + 1.2 = 1.4  (not 1.44)
// Discount acts as an independent multiplier on the final fee (0 – 0.95).

import 'package:flutter/material.dart';
import '/../db_service.dart';

class AdminFeesScreen extends StatefulWidget {
  const AdminFeesScreen({super.key});
  @override
  State<AdminFeesScreen> createState() => _AdminFeesScreenState();
}

class _AdminFeesScreenState extends State<AdminFeesScreen> {
  final _timeCtrl     = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _usageCtrl    = TextEditingController();
  final _discountCtrl = TextEditingController();
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final f = await DbService.getFees();
    _timeCtrl.text     = f['TimeMult'].toString();
    _locationCtrl.text = f['LocationMult'].toString();
    _usageCtrl.text    = f['UsageMult'].toString();
    _discountCtrl.text = f['Discount'].toString();
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    final time     = double.tryParse(_timeCtrl.text);
    final location = double.tryParse(_locationCtrl.text);
    final usage    = double.tryParse(_usageCtrl.text);
    final discount = double.tryParse(_discountCtrl.text);

    if (time == null || location == null || usage == null || discount == null) {
      setState(() => _error = 'All fields must be valid numbers.'); return;
    }
    if (discount < 0 || discount > 0.95) {
      setState(() => _error = 'Discount must be between 0 and 0.95.'); return;
    }
    setState(() => _error = null);
    await DbService.setFees(time, location, usage, discount);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fees updated.')));
    Navigator.of(context).pop();
  }

  double get _preview {
    final t = double.tryParse(_timeCtrl.text)     ?? 1.0;
    final l = double.tryParse(_locationCtrl.text) ?? 1.0;
    final u = double.tryParse(_usageCtrl.text)    ?? 1.0;
    final d = double.tryParse(_discountCtrl.text) ?? 0.0;
    // Linear additive: (t-1)+(l-1)+(u-1)+1 = t+l+u-2
    final combined = (t - 1) + (l - 1) + (u - 1) + 1;
    return combined * (1 - d);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('ADMIN — Fee Multipliers')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _MultField(ctrl: _timeCtrl,     label: 'Time Multiplier',     onChanged: () => setState(() {})),
                  const SizedBox(height: 16),
                  _MultField(ctrl: _locationCtrl, label: 'Location Multiplier', onChanged: () => setState(() {})),
                  const SizedBox(height: 16),
                  _MultField(ctrl: _usageCtrl,    label: 'Usage Multiplier',    onChanged: () => setState(() {})),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _discountCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Universal Discount (0 – 0.95)',
                      hintText: 'e.g. 0.10 = 10% off',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 24),

                  // Live preview
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Preview', style: Theme.of(context).textTheme.bodySmall),
                          const SizedBox(height: 6),
                          Text('Combined multiplier: ${_preview.toStringAsFixed(4)}×',
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 4),
                          Text('Formula: (T−1)+(L−1)+(U−1)+1, then ×(1−Discount)',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        style: TextStyle(color: cs.error, fontSize: 13),
                        textAlign: TextAlign.center),
                  ],
                  const SizedBox(height: 24),
                  ElevatedButton(onPressed: _save, child: const Text('Save')),
                ],
              ),
            ),
    );
  }
}

class _MultField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final VoidCallback onChanged;
  const _MultField({required this.ctrl, required this.label, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(labelText: label, hintText: 'e.g. 1.20'),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => onChanged(),
    );
  }
}