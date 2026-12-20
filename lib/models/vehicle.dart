import 'package:material_ui/material_ui.dart';

class Vehicle {
  const Vehicle({
    required this.id,
    this.type = 'Electric Bike',
    required this.brand,
    required this.model,
    this.batteryCapacityKwh = 0,
    this.currentBatteryPercent = 0,
    this.batteryVoltage,
    this.energyConsumptionWhPerKm,
    this.maxRangeKm,
    this.connectorRequirement,
    this.name,
    // legacy fields used by GarageScreen
    this.batteryLevel,
    this.rangeKm,
    this.status,
  });

  final String id;
  final String type; // Electric Bike | Electric Scooter
  final String brand;
  final String model;
  final double batteryCapacityKwh;
  final int currentBatteryPercent;
  final double? batteryVoltage;
  final double? energyConsumptionWhPerKm;
  final int? maxRangeKm;
  final String? connectorRequirement;
  final String? name;
  // Legacy support
  final int? batteryLevel;
  final int? rangeKm;
  final VehicleStatus? status;

  String get displayName => name ?? ('$brand $model').trim();
  int get batteryPercent => batteryLevel ?? currentBatteryPercent;
  int get estimatedRangeKm => rangeKm ?? maxRangeKm ?? 0;

  Vehicle copyWith({
    String? type,
    String? brand,
    String? model,
    double? batteryCapacityKwh,
    int? currentBatteryPercent,
    double? batteryVoltage,
    double? energyConsumptionWhPerKm,
    int? maxRangeKm,
    String? connectorRequirement,
    String? name,
  }) {
    return Vehicle(
      id: id,
      type: type ?? this.type,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      batteryCapacityKwh: batteryCapacityKwh ?? this.batteryCapacityKwh,
      currentBatteryPercent: currentBatteryPercent ?? this.currentBatteryPercent,
      batteryVoltage: batteryVoltage ?? this.batteryVoltage,
      energyConsumptionWhPerKm: energyConsumptionWhPerKm ?? this.energyConsumptionWhPerKm,
      maxRangeKm: maxRangeKm ?? this.maxRangeKm,
      connectorRequirement: connectorRequirement ?? this.connectorRequirement,
      name: name ?? this.name,
      batteryLevel: batteryLevel,
      rangeKm: rangeKm,
      status: status,
    );
  }
}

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
