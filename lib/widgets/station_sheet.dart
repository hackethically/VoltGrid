import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/station.dart';
import '../models/vehicle.dart';
import '../services/live_status_service.dart';
import '../services/server_clock.dart';

/// Bottom sheet shown when a map pin is tapped.
class StationSheet extends StatelessWidget {
  const StationSheet({
    super.key,
    required this.station,
    required this.live,
    required this.clock,
    required this.vehicle,
  });

  final Station station;
  final LiveStatusService live;
  final ServerClock clock;
  final Vehicle? vehicle;

  String _statusText(Connector c) {
    final s = live.statusFor(station.id, c.type);
    if (s == null) return 'No live data';
    final now = clock.now();
    if (live.isStale(s)) return 'Status unknown - last heard ${timeAgo(s.updatedAt, now)}';
    return '${s.free}/${s.total} free - updated ${timeAgo(s.updatedAt, now)}';
  }

  Future<void> _navigate() async {
    final p = station.position;
    final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${p.latitude},${p.longitude}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ListenableBuilder(
          listenable: live,
          builder: (context, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(station.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(station.operator, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(
                  'Data confidence ${(station.confidence * 100).round()}% - sources: ${station.sources.join(', ')}',
                  style: theme.textTheme.bodySmall,
                ),
                const Divider(height: 24),
                if (station.connectors.isEmpty) const Text('No connector details yet.'),
                for (final c in station.connectors)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                        '${c.label} - ${c.kw > 0 ? '${c.kw.round()} kW' : 'power unknown'} (x${c.qty})'),
                    subtitle: Text(_statusText(c)),
                    trailing: (vehicle != null && vehicle!.accepts(c.type))
                        ? const Icon(Icons.check_circle, color: Color(0xFF2E7D32))
                        : null,
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _navigate,
                    icon: const Icon(Icons.navigation),
                    label: const Text('Navigate'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}