// lib/screens/tabs/map_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'db_service.dart';
import 'session.dart';
import '../active_rent_screen.dart';

const _osloCenter = LatLng(59.9139, 10.7522);

const List<LatLng> _demoCoords = [
  LatLng(59.9145, 10.7488), LatLng(59.9160, 10.7510),
  LatLng(59.9120, 10.7560), LatLng(59.9130, 10.7490),
  LatLng(59.9155, 10.7530), LatLng(59.9170, 10.7470),
  LatLng(59.9110, 10.7545), LatLng(59.9140, 10.7610),
  LatLng(59.9125, 10.7505),
];

class MapTab extends StatefulWidget {
  const MapTab({super.key});
  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  final _mapCtrl = MapController();
  String _filter = 'All';
  List<Map<String, dynamic>> _vehicles = [];
  bool _loading = true;
  final _filterTypes = ['All', 'Car', 'Scooter', 'Bike'];

  bool get _isAdmin => Session.isAdmin_;

  Color _dotColor(String type, String status) {
    if (status == 'InMaintenance') return Colors.red.shade300;
    if (status == 'Rented')        return Colors.grey;
    switch (type) {
      case 'Car':     return Colors.blue;
      case 'Scooter': return Colors.orange;
      case 'Bike':    return Colors.green;
      default:        return Colors.grey;
    }
  }

  Future<void> _loadVehicles() async {
    setState(() => _loading = true);
    final v = await DbService.getVehicles(type: _filter, adminView: _isAdmin);
    setState(() { _vehicles = v; _loading = false; });
  }

  @override
  void initState() { super.initState(); _loadVehicles(); }

  void _showVehicleSheet(Map<String, dynamic> v) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _VehicleSheet(
        vehicle: v,
        isAdmin: _isAdmin,
        onRefresh: _loadVehicles,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Map'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: _FilterBar(
            selected: _filter,
            options: _filterTypes,
            onSelect: (f) { setState(() => _filter = f); _loadVehicles(); },
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
              mapController: _mapCtrl,
              options: const MapOptions(
                  initialCenter: _osloCenter, initialZoom: 14),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.oop_rental',
                ),
                MarkerLayer(
                  markers: _vehicles.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final v   = entry.value;
                    final pos = _demoCoords[idx % _demoCoords.length];
                    return Marker(
                      point: pos, width: 24, height: 24,
                      child: GestureDetector(
                        onTap: () => _showVehicleSheet(v),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _dotColor(v['type'], v['status']),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [const BoxShadow(blurRadius: 4, color: Colors.black38)],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
    );
  }
}

// ── Filter bar ───────────────────────────────────────────────────────────────
class _FilterBar extends StatelessWidget {
  final String selected;
  final List<String> options;
  final ValueChanged<String> onSelect;
  const _FilterBar({required this.selected, required this.options, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final opt = options[i];
          final sel = opt == selected;
          return ChoiceChip(
            label: Text(opt), selected: sel, onSelected: (_) => onSelect(opt),
            selectedColor: cs.primary,
            labelStyle: TextStyle(
                color: sel ? cs.onPrimary : cs.onSurface,
                fontWeight: FontWeight.w600),
          );
        },
      ),
    );
  }
}

// ── Vehicle bottom sheet ─────────────────────────────────────────────────────
class _VehicleSheet extends StatelessWidget {
  final Map<String, dynamic> vehicle;
  final bool isAdmin;
  final VoidCallback onRefresh;
  const _VehicleSheet({required this.vehicle, required this.isAdmin, required this.onRefresh});

  Future<void> _startRent(BuildContext ctx) async {
    final err = await DbService.startRent(
      vehicle['id'], Session.userID!, Session.isBanned ?? 0, Session.balance ?? 0);
    if (err != null) {
      if (!ctx.mounted) return;
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    if (!ctx.mounted) return;
    Navigator.of(ctx).pop();
    Navigator.of(ctx).push(
      MaterialPageRoute(builder: (_) => ActiveRentScreen(vehicle: vehicle)));
  }

  Future<void> _toggleMaintenance(BuildContext ctx) async {
    await DbService.toggleVehicleMaintenance(vehicle['id'], vehicle['status']);
    onRefresh();
    if (!ctx.mounted) return;
    Navigator.of(ctx).pop();
  }

  void _emitSound(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Sound'),
        content: const Text('Sound Emitted.'),
        actions: [TextButton(
          onPressed: () => Navigator.pop(_), child: const Text('OK'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = vehicle['status'] as String;
    final inMaint = status == 'InMaintenance';

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${vehicle['name']} ${vehicle['model']}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _Row(label: 'Type',    value: vehicle['type']),
          _Row(label: 'License', value: vehicle['license']),
          _Row(label: 'Mileage', value: '${vehicle['mileage']} km'),
          _Row(label: 'Fee',     value: '${vehicle['fee']} / hr'),
          _Row(label: 'Status',  value: status),
          const SizedBox(height: 24),

          // Regular users can only start rent on Available vehicles
          if (!isAdmin && status == 'Available')
            ElevatedButton(
              onPressed: () => _startRent(context),
              child: const Text('Start Rent')),

          // Admin controls
          if (isAdmin) ...[
            if (status == 'Available')
              ElevatedButton(
                onPressed: () => _startRent(context),
                child: const Text('Start Rent')),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _toggleMaintenance(context),
              icon: Icon(inMaint ? Icons.check_circle_outline : Icons.build_outlined),
              label: Text(inMaint ? 'Set Available' : 'Set Maintenance'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _emitSound(context),
              icon: const Icon(Icons.volume_up_outlined),
              label: const Text('Emit Sound'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        SizedBox(width: 80,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
        Text(value),
      ]),
    );
  }
}