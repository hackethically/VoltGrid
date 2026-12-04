import 'package:cloud_firestore/cloud_firestore.dart';

class Charger {
  final String chargerId;
  final String name;
  final String location;
  final GeoPoint locationPoint;
  final double pricePerKwh;
  final int connectorId;
  final String status;
  final String errorCode;

  Charger({
    required this.chargerId,
    required this.name,
    required this.location,
    required this.locationPoint,
    required this.pricePerKwh,
    required this.connectorId,
    required this.status,
    required this.errorCode,
  });

  static double _toDouble(dynamic value) {
    if (value == null) {
      return 0.0;
    }

    if (value is double) {
      return value;
    }

    if (value is int) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }

    return 0.0;
  }

  static int _toInt(dynamic value) {
    if (value == null) {
      return 1;
    }

    if (value is int) {
      return value;
    }

    if (value is double) {
      return value.toInt();
    }

    if (value is String) {
      return int.tryParse(value) ?? 1;
    }

    return 1;
  }

  factory Charger.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    final GeoPoint locationPoint =
        data['locationPoint'] ?? const GeoPoint(0.0, 0.0);

    return Charger(
      chargerId: data['chargerId'] ?? id,
      name: data['name'] ?? 'Unknown Charger',
      location: data['location'] ?? 'Location not available',
      locationPoint: locationPoint,
      pricePerKwh: _toDouble(data['pricePerKwh']),
      connectorId: _toInt(data['connectorId']),
      status: data['status'] ?? 'Unavailable',
      errorCode: data['errorCode'] ?? 'NoError',
    );
  }
}