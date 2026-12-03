import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/station.dart';
import 'server_clock.dart';

class LiveStatus {
  final int free;
  final int total;
  final DateTime updatedAt; // server-corrected UTC time of the last message
  const LiveStatus({required this.free, required this.total, required this.updatedAt});
}

enum Availability { free, busy, unknown }

/// DEMO ONLY: pretends to be a live feed.
/// Later, replace startSimulation() with a WebSocket / SSE connection to your
/// backend, and update _status whenever a status message arrives.
class LiveStatusService extends ChangeNotifier {
  LiveStatusService(this.clock);

  final ServerClock clock;

  /// If nothing is heard for this long, show "status unknown" instead of green.
  static const Duration staleAfter = Duration(minutes: 2);

  final Random _rng = Random();
  final Map<String, LiveStatus> _status = {};
  final Set<String> _silent = {}; // demo chargers that stop reporting
  Timer? _timer;

  String _key(String stationId, String type) => '$stationId|$type';

  void startSimulation(List<Station> stations) {
    final now = clock.now();
    for (final s in stations) {
      for (final c in s.connectors) {
        final k = _key(s.id, c.type);
        final silent = _rng.nextInt(10) == 0; // about 10% never report
        if (silent) _silent.add(k);
        _status[k] = LiveStatus(
          free: _rng.nextInt(c.qty + 1),
          total: c.qty,
          updatedAt: silent
              ? now.subtract(const Duration(minutes: 5))
              : now.subtract(Duration(seconds: _rng.nextInt(30))),
        );
      }
    }
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _tick());
  }

  void _tick() {
    if (_status.isEmpty) return;
    final now = clock.now();
    final keys = _status.keys.toList();

    // Heartbeat: every working charger "reports in".
    for (final k in keys) {
      if (_silent.contains(k)) continue;
      final old = _status[k]!;
      _status[k] = LiveStatus(free: old.free, total: old.total, updatedAt: now);
    }
    // A few chargers change state (someone plugs in or leaves).
    for (var i = 0; i < 5; i++) {
      final k = keys[_rng.nextInt(keys.length)];
      if (_silent.contains(k)) continue;
      final old = _status[k]!;
      _status[k] = LiveStatus(free: _rng.nextInt(old.total + 1), total: old.total, updatedAt: now);
    }
    notifyListeners();
  }

  LiveStatus? statusFor(String stationId, String type) => _status[_key(stationId, type)];

  bool isStale(LiveStatus s) => clock.now().difference(s.updatedAt) > staleAfter;

  /// Combines the given connectors of a station into one map-pin state.
  Availability availabilityOf(Station s, Iterable<Connector> connectors) {
    var anyUnknown = false;
    for (final c in connectors) {
      final st = statusFor(s.id, c.type);
      if (st == null || isStale(st)) {
        anyUnknown = true;
      } else if (st.free > 0) {
        return Availability.free;
      }
    }
    if (connectors.isEmpty || anyUnknown) return Availability.unknown;
    return Availability.busy;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
