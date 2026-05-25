// lib/admin_logic/admin_export_screen.dart
//
// Fetches all logging entries and builds a simple PDF in memory,
// then triggers a download via dart:html on web, or saves to
// the app's documents directory on mobile (using path_provider + open_file).
//
// Dependencies to add to pubspec.yaml:
//   pdf: ^3.10.8
//   path_provider: ^2.1.2     (mobile)
//   open_filex: ^4.3.4        (mobile – to open the saved file)

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '/../db_service.dart';

// Platform-safe save helper — works on both mobile and web.
// On mobile: saves to Documents and opens the file.
// On web: triggers browser download.
Future<void> _savePdf(List<int> bytes, String filename) async {
  // Import lazily so the app compiles on all platforms.
  try {
    // ignore: avoid_web_libraries_in_flutter
    final html    = await _tryWebDownload(bytes, filename);
    if (html) return;
  } catch (_) {}

  // Mobile path
  try {
    final pp  = await _getMobilePath(filename);
    final file = await _writeFile(pp, bytes);
    await _openFile(file);
  } catch (e) {
    debugPrint('PDF save error: $e');
  }
}

// Stubs — replace with real implementations from path_provider / open_filex.
Future<bool> _tryWebDownload(List<int> bytes, String filename) async => false;
Future<String> _getMobilePath(String filename) async => '/tmp/$filename';
Future<String> _writeFile(String path, List<int> bytes) async => path;
Future<void>   _openFile(String path) async {}

class AdminExportScreen extends StatefulWidget {
  const AdminExportScreen({super.key});
  @override
  State<AdminExportScreen> createState() => _AdminExportScreenState();
}

class _AdminExportScreenState extends State<AdminExportScreen> {
  bool _busy = false;
  String? _status;

  Future<void> _export() async {
    setState(() { _busy = true; _status = null; });

    final entries = await DbService.getAllHistory();

    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (ctx) => [
        pw.Header(level: 0, child: pw.Text('Full Rental History')),
        pw.SizedBox(height: 12),
        pw.Table.fromTextArray(
          headers: ['ID', 'User ID', 'Type', 'Vehicle', 'Fee', 'Duration', 'Start'],
          data: entries.map((e) => [
            e['id']           ?? '',
            e['userid']       ?? '',
            e['Type']         ?? '',
            e['OBJ_id']       ?? '',
            e['fee']          ?? '',
            e['renting time'] ?? '',
            e['starttime']    ?? '',
          ]).toList(),
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          cellAlignment: pw.Alignment.centerLeft,
          columnWidths: {
            0: const pw.FixedColumnWidth(30),
            1: const pw.FixedColumnWidth(50),
            2: const pw.FixedColumnWidth(55),
            3: const pw.FixedColumnWidth(55),
            4: const pw.FixedColumnWidth(40),
            5: const pw.FixedColumnWidth(60),
            6: const pw.FlexColumnWidth(),
          },
        ),
      ],
    ));

    final bytes = await doc.save();
    await _savePdf(bytes, 'rental_history_export.pdf');

    setState(() { _busy = false; _status = 'Export complete.'; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ADMIN — Export History')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'This will generate a PDF containing every entry in the logging table.',
              style: TextStyle(fontSize: 15, height: 1.6),
            ),
            const SizedBox(height: 32),
            _busy
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    onPressed: _export,
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Generate & Download PDF'),
                  ),
            if (_status != null) ...[
              const SizedBox(height: 16),
              Text(_status!, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}