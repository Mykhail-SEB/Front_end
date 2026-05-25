// lib/screens/tabs/profile_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'session.dart';
import 'db_service.dart';
import '../login_screen.dart';

// ═══════════════════════════════════════════════════════════════════════════
// PROFILE TAB
// ═══════════════════════════════════════════════════════════════════════════
class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  // ── Edit-profile dialog ──────────────────────────────────────────────────
  Future<void> _openEditProfile() async {
    final nameCtrl    = TextEditingController(text: Session.name);
    final surnameCtrl = TextEditingController(text: Session.surname);
    final phoneCtrl   = TextEditingController(text: Session.phoneNumber);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Name')),
          const SizedBox(height: 12),
          TextField(controller: surnameCtrl,
              decoration: const InputDecoration(labelText: 'Surname')),
          const SizedBox(height: 12),
          TextField(controller: phoneCtrl,
              decoration: const InputDecoration(labelText: 'Phone Number'),
              keyboardType: TextInputType.phone),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save')),
        ],
      ),
    );

    if (saved != true) return;
    await DbService.updateProfile(Session.userID!,
        name: nameCtrl.text.trim(),
        surname: surnameCtrl.text.trim(),
        phone: phoneCtrl.text.trim());
    setState(() {
      Session.name        = nameCtrl.text.trim();
      Session.surname     = surnameCtrl.text.trim();
      Session.phoneNumber = phoneCtrl.text.trim();
    });
  }

  // ── Payment details screen ───────────────────────────────────────────────
  void _openPayment() => Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const PaymentDetailsScreen()));

  // ── App-use request ──────────────────────────────────────────────────────
  Future<void> _sendRequest() async {
    await DbService.submitAppRequest(Session.userID!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request submitted! An admin will review it.')));
  }

  @override
  Widget build(BuildContext context) {
    final cs     = Theme.of(context).colorScheme;
    final banned = (Session.isBanned ?? 0) == 1 ? 'True' : 'False';
    final canUse = (Session.canUseApp ?? 0) == 1 ? 'Approved' : 'Pending / Not approved';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit profile',
            onPressed: _openEditProfile,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // ── Avatar ────────────────────────────────────────────────────────
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: cs.primary,
              child: Text(
                Session.name?.isNotEmpty == true ? Session.name![0] : '?',
                style: const TextStyle(fontSize: 32, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 32),

          // ── Info rows ─────────────────────────────────────────────────────
          _InfoTile(label: 'Name',    value: Session.name    ?? '—'),
          _InfoTile(label: 'Surname', value: Session.surname ?? '—'),
          _InfoTile(label: 'Number',
              value: Session.phoneNumber?.isNotEmpty == true
                  ? Session.phoneNumber!
                  : '—'),
          _InfoTile(label: 'Balance',
              value: '${Session.balance?.toStringAsFixed(2) ?? '0.00'} NOK'),
          _InfoTile(label: 'Banned',  value: banned),
          _InfoTile(label: 'App use', value: canUse),

          const Divider(height: 40),

          // ── Payment details button ────────────────────────────────────────
          ListTile(
            leading: const Icon(Icons.credit_card_outlined),
            title: const Text('Payment Details'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openPayment,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            tileColor: Theme.of(context).colorScheme.surface,
          ),
          const SizedBox(height: 12),

          // ── Request app access ────────────────────────────────────────────
          if ((Session.canUseApp ?? 0) == 0)
            OutlinedButton.icon(
              onPressed: _sendRequest,
              icon: const Icon(Icons.send_outlined),
              label: const Text('Request App Access'),
            ),

          const SizedBox(height: 24),

          // ── Logout ────────────────────────────────────────────────────────
          OutlinedButton.icon(
            onPressed: () {
              Session.clear();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PAYMENT DETAILS SCREEN
// ═══════════════════════════════════════════════════════════════════════════
class PaymentDetailsScreen extends StatefulWidget {
  const PaymentDetailsScreen({super.key});
  @override
  State<PaymentDetailsScreen> createState() => _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> {
  final _cardCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DbService.getPaymentDetails(Session.userID!);
    if (data != null) {
      _cardCtrl.text = data['CardIndex']  ?? '';
      _dateCtrl.text = data['DateActive'] ?? '';
      _codeCtrl.text = data['Code']       ?? '';
    }
    setState(() => _loading = false);
  }

  // Validate XXXX-XXXX-XXXX-XXXX
  bool _validCard(String v) =>
      RegExp(r'^\d{4}-\d{4}-\d{4}-\d{4}$').hasMatch(v);

  // Validate YYYY-MM-DD
bool _validDate(String v) =>
    RegExp(r'^\d{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$').hasMatch(v);

  // Validate 3-digit code
  bool _validCode(String v) => RegExp(r'^\d{3}$').hasMatch(v);

  Future<void> _save() async {
    final card = _cardCtrl.text.trim();
    final date = _dateCtrl.text.trim();
    final code = _codeCtrl.text.trim();

    if (!_validCard(card)) {
      setState(() => _error = 'Card must be in format XXXX-XXXX-XXXX-XXXX');
      return;
    }
    if (!_validDate(date)) {
      setState(() => _error = 'Date must be in format YYYY-MM-DD');
      return;
    }
    if (!_validCode(code)) {
      setState(() => _error = 'Security code must be exactly 3 digits');
      return;
    }

    setState(() => _error = null);
    await DbService.upsertPaymentDetails(Session.userID!, card, date, code);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Payment details saved.')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Details')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Card number with auto-dash formatter
                  TextField(
                    controller: _cardCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Card Number',
                      hintText:  'XXXX-XXXX-XXXX-XXXX',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [_CardNumberFormatter()],
                    maxLength: 19,
                  ),
                  const SizedBox(height: 16),

                  // Expiry date
                  TextField(
                    controller: _dateCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Expiry Date',
                      hintText:  'YYYY-MM-DD',
                    ),
                    keyboardType: TextInputType.datetime,
                    inputFormatters: [_DateFormatter()],
                    maxLength: 10,
                  ),
                  const SizedBox(height: 16),

                  // CVV
                  TextField(
                    controller: _codeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Security Code',
                      hintText:  '3 digits',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    obscureText: true,
                    maxLength: 3,
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 8),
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

// ── Input formatters ────────────────────────────────────────────────────────

/// Auto-inserts dashes: 4-4-4-4 pattern.
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue old, TextEditingValue next) {
    final digits = next.text.replaceAll(RegExp(r'[^0-9]'), '');
    final buf = StringBuffer();
    for (int i = 0; i < digits.length && i < 16; i++) {
      if (i > 0 && i % 4 == 0) buf.write('-');
      buf.write(digits[i]);
    }
    final s = buf.toString();
    return next.copyWith(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}

/// Auto-inserts dash: YYYY-MM-DD pattern.
class _DateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue old, TextEditingValue next) {
    final digits = next.text.replaceAll(RegExp(r'[^0-9]'), '');
    final buf = StringBuffer();
    
    for (int i = 0; i < digits.length && i < 8; i++) {
      if (i == 4) buf.write('-'); // dash after YYYY
      if (i == 6) buf.write('-'); // dash after MM
      buf.write(digits[i]);
    }
    final s = buf.toString();
    
    return next.copyWith(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ═══════════════════════════════════════════════════════════════════════════
class _InfoTile extends StatelessWidget {
  final String label, value;
  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        SizedBox(width: 90,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 15))),
      ]),
    );
  }
}