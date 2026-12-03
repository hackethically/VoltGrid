import 'package:flutter/material.dart';

import 'models/station.dart';
import 'screens/map_screen.dart';
import 'services/live_status_service.dart';
import 'services/server_clock.dart';
import 'services/station_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final clock = ServerClock();
  await clock.sync(); // 1. get one trusted time first

  final stations = await StationRepository().load(); // 2. load chargers
  final live = LiveStatusService(clock)..startSimulation(stations); // 3. demo live status

  runApp(VoltGridApp(stations: stations, live: live, clock: clock));
}

class VoltGridApp extends StatelessWidget {
  const VoltGridApp({
    super.key,
    required this.stations,
    required this.live,
    required this.clock,
  });

  final List<Station> stations;
  final LiveStatusService live;
  final ServerClock clock;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoltGrid',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF0B6E4F), useMaterial3: true),
      home: MapScreen(stations: stations, live: live, clock: clock),
    );
  }
}
