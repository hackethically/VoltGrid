import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/station.dart';

/// Loads stations from assets/stations.geojson (made by build_charger_list.py).
/// Later you can replace this with an HTTP call to your own backend.
class StationRepository {
  Future<List<Station>> load() async {
    final text = await rootBundle.loadString('assets/stations.geojson');
    final data = jsonDecode(text) as Map<String, dynamic>;
    final features = (data['features'] as List).cast<Map<String, dynamic>>();
    return features.map(Station.fromFeature).toList();
  }
}