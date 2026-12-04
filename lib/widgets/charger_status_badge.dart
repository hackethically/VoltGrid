import 'package:flutter/material.dart';

class ChargerStatusBadge extends StatelessWidget {
  final String status;

  const ChargerStatusBadge({
    super.key,
    required this.status,
  });

  Color getStatusColor() {
    switch (status) {
      case 'Available':
        return Colors.green;
      case 'Preparing':
        return Colors.orange;
      case 'Charging':
        return Colors.blue;
      case 'Finishing':
        return Colors.purple;
      case 'Reserved':
        return Colors.amber;
      case 'Unavailable':
      case 'Faulted':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getStatusText() {
    switch (status) {
      case 'Available':
        return 'Available';
      case 'Preparing':
        return 'Preparing';
      case 'Charging':
        return 'Charging';
      case 'SuspendedEVSE':
        return 'Suspended by charger';
      case 'SuspendedEV':
        return 'Suspended by vehicle';
      case 'Finishing':
        return 'Finishing';
      case 'Reserved':
        return 'Reserved';
      case 'Unavailable':
        return 'Unavailable';
      case 'Faulted':
        return 'Faulted';
      default:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = getStatusColor();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 8,
            width: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            getStatusText(),
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}