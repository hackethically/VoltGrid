/// Connector types come from your compatibility table.
/// Verify each model against the manufacturer spec sheet before launch,
/// and add newer models here (later: load this list from your backend).
class Vehicle {
  final String brand;
  final String model;
  final String ac; // AC connector type
  final String dc; // DC fast connector type

  const Vehicle(this.brand, this.model, this.ac, this.dc);

  String get label => '$brand $model';

  bool accepts(String connectorType) => connectorType == ac || connectorType == dc;
}

const List<Vehicle> vehicles = [
  Vehicle('Tata', 'Nexon EV', 'TYPE2', 'CCS2'),
  Vehicle('Tata', 'Tiago EV', 'TYPE2', 'CCS2'),
  Vehicle('Tata', 'Punch EV', 'TYPE2', 'CCS2'),
  Vehicle('Tata', 'Curvv EV', 'TYPE2', 'CCS2'),
  Vehicle('MG', 'ZS EV', 'TYPE2', 'CCS2'),
  Vehicle('MG', 'Comet EV', 'TYPE2', 'CCS2'),
  Vehicle('MG', 'Windsor EV', 'TYPE2', 'CCS2'),
  Vehicle('Mahindra', 'XUV400', 'TYPE2', 'CCS2'),
  Vehicle('BYD', 'Atto 3', 'TYPE2', 'CCS2'),
  Vehicle('BYD', 'e6', 'TYPE2', 'CCS2'),
  Vehicle('BYD', 'Seal', 'TYPE2', 'CCS2'),
  Vehicle('Hyundai', 'Ioniq 5', 'TYPE2', 'CCS2'),
  Vehicle('Hyundai', 'Kona EV', 'TYPE2', 'CCS2'),
  Vehicle('Kia', 'EV6', 'TYPE2', 'CCS2'),
  Vehicle('BMW', 'iX', 'TYPE2', 'CCS2'),
  Vehicle('Mercedes', 'EQE', 'TYPE2', 'CCS2'),
  Vehicle('Audi', 'e-tron', 'TYPE2', 'CCS2'),
  Vehicle('Volvo', 'XC40 Recharge', 'TYPE2', 'CCS2'),
  Vehicle('Mahindra', 'eVerito (older fleet)', 'BHARAT_AC001', 'BHARAT_DC001'),
];