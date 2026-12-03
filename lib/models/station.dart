import 'package:latlong2/latlong.dart';

/// One plug type at a station, e.g. CCS2 60 kW x2.
class Connector {
  final String type; // TYPE2, CCS2, CHADEMO, BHARAT_AC001, BHARAT_DC001, LEV_AC ...
  final double kw;
  final int qty;

  Connector({required this.type, required this.kw, required this.qty});

  String get label => connectorLabel(type);
  bool get isFast => kw >= 50;
}

String connectorLabel(String type) {
  switch (type) {
    case 'TYPE2':
      return 'Type 2 (AC)';
    case 'CCS2':
      return 'CCS2 (DC fast)';
    case 'CHADEMO':
      return 'CHAdeMO';
    case 'BHARAT_AC001':
      return 'Bharat AC-001';
    case 'BHARAT_DC001':
      return 'Bharat DC-001';
    case 'LEV_AC':
      return 'LEV AC (2W/3W)';
    case 'LEV_DC':
      return 'LEV DC (2W/3W)';
    default:
      return type;
  }
}

class Station {
  final String id;
  final String name;
  final String operator;
  final LatLng position;
  final double confidence; // 0..1, from your Python merge script
  final List<String> sources;
  final List<Connector> connectors;

  Station({
    required this.id,
    required this.name,
    required this.operator,
    required this.position,
    required this.confidence,
    required this.sources,
    required this.connectors,
  });

  /// Builds a Station from one GeoJSON feature written by build_charger_list.py
  factory Station.fromFeature(Map<String, dynamic> f) {
    final props = Map<String, dynamic>.from(f['properties'] as Map);
    final coords = f['geometry']['coordinates'] as List;
    final lon = (coords[0] as num).toDouble();
    final lat = (coords[1] as num).toDouble();

    final conns = <Connector>[];
    final raw = props['connectors'];
    if (raw is Map) {
      raw.forEach((key, value) {
        final m = value as Map;
        conns.add(Connector(
          type: key.toString(),
          kw: (m['kw'] as num?)?.toDouble() ?? 0,
          qty: (m['qty'] as num?)?.toInt() ?? 1,
        ));
      });
    }

    final name = (props['name'] ?? '').toString();
    final op = (props['operator'] ?? '').toString();

    return Station(
      id: props['id'].toString(),
      name: name.isEmpty ? 'Unnamed charger' : name,
      operator: op.isEmpty ? 'Unknown operator' : op,
      position: LatLng(lat, lon),
      confidence: (props['confidence'] as num?)?.toDouble() ?? 0.4,
      sources: ((props['sources'] as List?) ?? []).map((e) => e.toString()).toList(),
      connectors: conns,
    );
  }
}