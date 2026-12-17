import 'package:material_ui/material_ui.dart';

enum VehicleStatus { ready, charging, maintenance }

extension VehicleStatusX on VehicleStatus {
  String get label => switch (this) {
        VehicleStatus.ready => 'Ready to ride',
        VehicleStatus.charging => 'Charging',
        VehicleStatus.maintenance => 'Needs service',
      };

  IconData get icon => switch (this) {
        VehicleStatus.ready => Icons.check_circle_outline,
        VehicleStatus.charging => Icons.battery_charging_full,
        VehicleStatus.maintenance => Icons.build_outlined,
      };

  Color get color => switch (this) {
        VehicleStatus.ready => Colors.green,
        VehicleStatus.charging => Colors.orange,
        VehicleStatus.maintenance => Colors.red,
      };
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.name,
    required this.model,
    required this.batteryLevel,
    required this.rangeKm,
    required this.status,
  });

  final String id;
  final String name;
  final String model;
  final int batteryLevel;
  final int rangeKm;
  final VehicleStatus status;
}
