import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import 'edit_vehicle_screen.dart';

class VehicleProfileScreen extends StatefulWidget {
  const VehicleProfileScreen({super.key});
  @override
  State<VehicleProfileScreen> createState() => _VehicleProfileScreenState();
}

class _VehicleProfileScreenState extends State<VehicleProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final v = AppStore.instance.vehicle;
    return Scaffold(
      appBar: AppBar(title: const Text('My Vehicle')),
      backgroundColor: AppTheme.skyLight,
      body: SafeArea(child: v == null ? _empty(context) : _content(context, v)),
    );
  }

  Widget _empty(BuildContext context) {
    return Center(child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.two_wheeler, size: 72, color: Color(0xFF7FB6D5)),
        const SizedBox(height: 14),
        const Text('No vehicle added', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
        const SizedBox(height: 8),
        const Text('Add your electric bike or scooter to enable range estimation and compatibility checks.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.mutedText)),
        const SizedBox(height: 18),
        FilledButton.icon(onPressed: () => _openEdit(context), icon: const Icon(Icons.add), label: const Text('Add Vehicle')),
      ]),
    ));
  }

  Widget _content(BuildContext context, dynamic v) {
    return ListView(padding: const EdgeInsets.all(20), children: [
      SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(color: const Color(0xFFEAF6FD), borderRadius: BorderRadius.circular(16)), child: Icon(v.type == 'Electric Scooter' ? Icons.electric_scooter : Icons.electric_bike, color: AppTheme.buttonBlue, size: 30)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(v.displayName as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
            Text(v.type as String, style: const TextStyle(color: AppTheme.mutedText)),
          ])),
        ]),
        const SizedBox(height: 16),
        const Divider(),
        KeyValueRow(label: 'Brand', value: v.brand as String),
        KeyValueRow(label: 'Model', value: v.model as String),
        KeyValueRow(label: 'Battery capacity', value: '${(v.batteryCapacityKwh as double).toStringAsFixed(2)} kWh'),
        KeyValueRow(label: 'Battery voltage', value: v.batteryVoltage != null ? '${v.batteryVoltage} V' : 'Not provided'),
        KeyValueRow(label: 'Energy use', value: v.energyConsumptionWhPerKm != null ? '${v.energyConsumptionWhPerKm} Wh/km' : 'Not provided'),
        KeyValueRow(label: 'Max range', value: v.maxRangeKm != null ? '${v.maxRangeKm} km' : 'Not provided'),
        KeyValueRow(label: 'Connector/req.', value: (v.connectorRequirement as String?)?.isNotEmpty == true ? v.connectorRequirement as String : 'Not provided'),
        KeyValueRow(label: 'Current battery', value: '${v.currentBatteryPercent}%'),
      ])),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFFEAF6FD), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFBFE3FA))),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline, color: AppTheme.primaryNavy),
          SizedBox(width: 10),
          Expanded(child: Text('Vehicle information is used for range estimation and compatibility checking. Values you enter are treated as user-provided (demo) and are not verified against manufacturer databases.', style: TextStyle(color: AppTheme.darkText, fontSize: 13, height: 1.35))),
        ]),
      ),
      const SizedBox(height: 18),
      SizedBox(height: 50, child: FilledButton.icon(onPressed: () => _openEdit(context), icon: const Icon(Icons.edit_outlined), label: const Text('Edit Vehicle'))),
      const SizedBox(height: 10),
      SizedBox(height: 50, child: OutlinedButton.icon(onPressed: () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const EditVehicleScreen())); }, icon: const Icon(Icons.add), label: const Text('Add / Replace Vehicle'))),
    ]);
  }

  Future<void> _openEdit(BuildContext context) async {
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const EditVehicleScreen()));
    setState(() {});
  }
}
