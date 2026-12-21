import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import '../vehicle/vehicle_profile_screen.dart';

class RangeEstimatorScreen extends StatefulWidget {
  const RangeEstimatorScreen({super.key});
  @override
  State<RangeEstimatorScreen> createState() => _RangeEstimatorScreenState();
}

class _RangeEstimatorScreenState extends State<RangeEstimatorScreen> {
  double _percent = 50;
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    final v = AppStore.instance.vehicle;
    _percent = (v?.currentBatteryPercent ?? 50).toDouble();
    _controller.text = _percent.round().toString();
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  void _syncFromText() {
    final n = int.tryParse(_controller.text.trim());
    if (n != null && n >= 0 && n <= 100) setState(() => _percent = n.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final v = AppStore.instance.vehicle;
    return Scaffold(
      appBar: AppBar(title: const Text('Battery Range Estimator')),
      backgroundColor: AppTheme.skyLight,
      body: v == null ? _noVehicle(context) : _body(context, v),
    );
  }

  Widget _noVehicle(BuildContext context) {
    return MessageState(icon: Icons.two_wheeler, title: 'No vehicle profile found', message: 'Add your vehicle to estimate remaining driving range.', actionLabel: 'Add Vehicle', onAction: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const VehicleProfileScreen())); if (mounted) setState(() {}); });
  }

  Widget _body(BuildContext context, dynamic v) {
    final capacity = v.batteryCapacityKwh as double;

    final consumption = v.energyConsumptionWhPerKm as double?; // Wh/km
    final maxRange = v.maxRangeKm as int?;
    final remainingKwh = capacity * (_percent / 100.0);
    double? estimatedKm;
    String method = '';
    if (consumption != null && consumption > 0) {
      estimatedKm = (remainingKwh * 1000) / consumption;
      method = 'Based on battery capacity (${capacity.toStringAsFixed(2)} kWh) and consumption (${consumption.toStringAsFixed(0)} Wh/km).';
    } else if (maxRange != null && maxRange > 0) {
      estimatedKm = maxRange * (_percent / 100.0);
      method = 'Based on your vehicle\'s max range ($maxRange km) and current battery %.';
    } else {
      method = 'Not enough vehicle data. Add energy consumption (Wh/km) or max range to calculate an estimate.';
    }

    return ListView(padding: const EdgeInsets.all(20), children: [
      SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Selected Vehicle', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
        const SizedBox(height: 8),
        KeyValueRow(label: 'Vehicle', value: v.displayName as String),
        KeyValueRow(label: 'Type', value: v.type as String),
        KeyValueRow(label: 'Battery capacity', value: '${capacity.toStringAsFixed(2)} kWh'),
        KeyValueRow(label: 'Consumption', value: consumption != null ? '${consumption.toStringAsFixed(0)} Wh/km' : 'Not provided'),
        KeyValueRow(label: 'Max range', value: maxRange != null ? '$maxRange km' : 'Not provided'),
      ])),
      const SizedBox(height: 12),
      SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Current Battery Percentage', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)),
        Slider(value: _percent, min: 0, max: 100, divisions: 100, label: '${_percent.round()}%', onChanged: (val) { setState(() { _percent = val; _controller.text = val.round().toString(); }); }),
        Row(children: [
          SizedBox(width: 110, child: TextField(controller: _controller, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Percent'), onChanged: (_) => _syncFromText())),
          const SizedBox(width: 12),
          const Expanded(child: Text('Adjust slider or enter a value (0-100).', style: TextStyle(color: AppTheme.mutedText, fontSize: 12))),
        ]),
      ])),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF039BE5), Color(0xFF4FC3F7)]), borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Estimate Result', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text('Current Battery: ${_percent.round()}%', style: const TextStyle(color: Colors.white, fontSize: 16)),
          const SizedBox(height: 6),
          Text('Remaining Energy: ${remainingKwh.toStringAsFixed(2)} kWh', style: const TextStyle(color: Colors.white, fontSize: 14)),
          const SizedBox(height: 8),
          Text(estimatedKm != null ? 'Estimated Remaining Range: ${estimatedKm.toStringAsFixed(1)} km' : 'Estimated Remaining Range: N/A', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(estimatedKm != null ? 'Estimation status: Calculated (demo formula)' : 'Estimation status: Missing data', style: const TextStyle(color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 12),
      SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('How this was calculated', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)),
        const SizedBox(height: 6),
        Text(method, style: const TextStyle(color: AppTheme.mutedText)),
        const SizedBox(height: 10),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF8E7), borderRadius: BorderRadius.circular(10)), child: const Text('Actual range may vary depending on speed, road conditions, load, riding style, and battery condition. This is not a real-time battery reading or a trained AI prediction.', style: TextStyle(color: Color(0xFF7A5A00), fontSize: 12))),
      ])),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const VehicleProfileScreen())); if (mounted) setState(() {}); }, icon: const Icon(Icons.edit_outlined), label: const Text('Update Vehicle Profile')),
    ]);
  }
}



