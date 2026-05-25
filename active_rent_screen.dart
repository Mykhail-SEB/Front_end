// lib/screens/active_rent_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'db_service.dart';
import 'session.dart';

// Vehicle's "current" position — stationary for demo
const _vehiclePos = LatLng(59.9139, 10.7522);

class ActiveRentScreen extends StatefulWidget {
  final Map<String, dynamic> vehicle;
  const ActiveRentScreen({super.key, required this.vehicle});

  @override
  State<ActiveRentScreen> createState() => _ActiveRentScreenState();
}

class _ActiveRentScreenState extends State<ActiveRentScreen> {
  final DateTime _startTime = DateTime.now();
  bool _ending = false;

  Future<void> _endSession() async {
    setState(() => _ending = true);
    await DbService.finishRent(
      widget.vehicle['id'],
      Session.userID!,
      widget.vehicle['type'],
      widget.vehicle['fee'],
      _startTime,
    );

    // Deduct fee from balance (approximate: fee * fraction of hour elapsed)
    final elapsed = DateTime.now().difference(_startTime).inMinutes / 60.0;
    final charge  = (widget.vehicle['fee'] as double) * elapsed;
    Session.balance = (Session.balance ?? 0) - charge;

    if (!mounted) return;
    Navigator.of(context).pop(); // return to Main
  }

  @override
  Widget build(BuildContext context) {
    final v  = widget.vehicle;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('Renting ${v['name']} ${v['model']}')),
      body: Stack(
        children: [
          // Map showing stationary vehicle
          FlutterMap(
            options: const MapOptions(
              initialCenter: _vehiclePos,
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.oop_rental',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _vehiclePos,
                    width: 36,
                    height: 36,
                    child: Container(
                      decoration: BoxDecoration(
                        color: cs.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.directions_car, size: 20, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Bottom panel
          Positioned(
            left: 16, right: 16, bottom: 32,
            child: _ending
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    onPressed: _endSession,
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: const Text('End the session'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
