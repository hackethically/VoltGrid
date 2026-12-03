import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/station.dart';
import '../models/vehicle.dart';
import '../services/live_status_service.dart';
import '../services/server_clock.dart';
import '../widgets/station_sheet.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.stations,
    required this.live,
    required this.clock,
  });

  final List<Station> stations;
  final LiveStatusService live;
  final ServerClock clock;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _map = MapController();
  Vehicle? _vehicle; // null = show all chargers
  bool _fastOnly = false; // 50 kW and above
  bool _freeOnly = false; // only chargers with a free plug

  final LatLng _mumbai = LatLng(19.0760, 72.8777);
  final LatLng _pune = LatLng(18.5204, 73.8567);

  bool get _filtering => _vehicle != null || _fastOnly;

  /// Connectors of a station that pass the current "my car" and "fast" filters.
  List<Connector> _relevant(Station s) {
    return s.connectors.where((c) {
      if (_vehicle != null && !_vehicle!.accepts(c.type)) return false;
      if (_fastOnly && !c.isFast) return false;
      return true;
    }).toList();
  }

  Color _color(Availability a) {
    switch (a) {
      case Availability.free:
        return const Color(0xFF2E7D32); // green
      case Availability.busy:
        return const Color(0xFFC62828); // red
      case Availability.unknown:
        return const Color(0xFF757575); // grey
    }
  }

  List<Marker> _markers() {
    final markers = <Marker>[];
    for (final s in widget.stations) {
      final conns = _relevant(s);
      if (_filtering && conns.isEmpty) continue; // plug does not fit this car
      final a = widget.live.availabilityOf(s, conns.isEmpty ? s.connectors : conns);
      if (_freeOnly && a != Availability.free) continue;
      markers.add(Marker(
        point: s.position,
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _openSheet(s),
          child: Icon(Icons.ev_station, size: 34, color: _color(a)),
        ),
      ));
    }
    return markers;
  }

  void _openSheet(Station s) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => StationSheet(
        station: s,
        live: widget.live,
        clock: widget.clock,
        vehicle: _vehicle,
      ),
    );
  }

  Widget _filterCard() {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButton<Vehicle?>(
              isExpanded: true,
              value: _vehicle,
              hint: const Text('My car'),
              items: [
                const DropdownMenuItem<Vehicle?>(value: null, child: Text('Show all chargers')),
                ...vehicles.map((v) => DropdownMenuItem<Vehicle?>(value: v, child: Text(v.label))),
              ],
              onChanged: (v) => setState(() => _vehicle = v),
            ),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('Fast (50 kW+)'),
                  selected: _fastOnly,
                  onSelected: (v) => setState(() => _fastOnly = v),
                ),
                FilterChip(
                  label: const Text('Free now'),
                  selected: _freeOnly,
                  onSelected: (v) => setState(() => _freeOnly = v),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legend(int count) {
    Widget dot(Color c, String t) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 12, color: c),
            const SizedBox(width: 4),
            Text(t, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 10),
          ],
        );
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dot(_color(Availability.free), 'Free'),
            dot(_color(Availability.busy), 'Busy'),
            dot(_color(Availability.unknown), 'Unknown'),
            Text('$count shown', style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VoltGrid')),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'mumbai',
            onPressed: () => _map.move(_mumbai, 11),
            child: const Text('MUM'),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'pune',
            onPressed: () => _map.move(_pune, 11),
            child: const Text('PUN'),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.live,
        builder: (context, _) {
          final markers = _markers();
          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: LatLng(18.85, 73.3), // between Mumbai and Pune
                  initialZoom: 8.5,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.voltgrid',
                  ),
                  MarkerLayer(markers: markers),
                  RichAttributionWidget(
                    attributions: [TextSourceAttribution('OpenStreetMap contributors')],
                  ),
                ],
              ),
              Positioned(top: 0, left: 0, right: 0, child: _filterCard()),
              Positioned(bottom: 0, left: 0, child: _legend(markers.length)),
            ],
          );
        },
      ),
    );
  }
}