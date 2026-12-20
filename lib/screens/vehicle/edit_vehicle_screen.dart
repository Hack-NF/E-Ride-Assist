import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../models/vehicle.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';

class EditVehicleScreen extends StatefulWidget {
  const EditVehicleScreen({super.key});
  @override
  State<EditVehicleScreen> createState() => _EditVehicleScreenState();
}

class _EditVehicleScreenState extends State<EditVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _type;
  late final TextEditingController _brand;
  late final TextEditingController _model;
  late final TextEditingController _capacity;
  late final TextEditingController _voltage;
  late final TextEditingController _consumption;
  late final TextEditingController _maxRange;
  late final TextEditingController _connector;
  double _batteryPercent = 50;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final v = AppStore.instance.vehicle;
    _type = v?.type ?? 'Electric Bike';
    _brand = TextEditingController(text: v?.brand ?? '');
    _model = TextEditingController(text: v?.model ?? '');
    _capacity = TextEditingController(text: v != null && v.batteryCapacityKwh > 0 ? v.batteryCapacityKwh.toString() : '');
    _voltage = TextEditingController(text: v?.batteryVoltage?.toString() ?? '');
    _consumption = TextEditingController(text: v?.energyConsumptionWhPerKm?.toString() ?? '');
    _maxRange = TextEditingController(text: v?.maxRangeKm?.toString() ?? '');
    _connector = TextEditingController(text: v?.connectorRequirement ?? '');
    _batteryPercent = (v?.currentBatteryPercent ?? 50).toDouble();
  }

  @override
  void dispose() { _brand.dispose(); _model.dispose(); _capacity.dispose(); _voltage.dispose(); _consumption.dispose(); _maxRange.dispose(); _connector.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final v = Vehicle(
      id: AppStore.instance.vehicle?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      type: _type,
      brand: _brand.text.trim(),
      model: _model.text.trim(),
      batteryCapacityKwh: double.parse(_capacity.text.trim()),
      currentBatteryPercent: _batteryPercent.round(),
      batteryVoltage: _voltage.text.trim().isEmpty ? null : double.tryParse(_voltage.text.trim()),
      energyConsumptionWhPerKm: _consumption.text.trim().isEmpty ? null : double.tryParse(_consumption.text.trim()),
      maxRangeKm: _maxRange.text.trim().isEmpty ? null : int.tryParse(_maxRange.text.trim()),
      connectorRequirement: _connector.text.trim().isEmpty ? null : _connector.text.trim(),
    );
    AppStore.instance.vehicle = v;
    if (!mounted) return;
    setState(() => _saving = false);
    showAppSnack(context, 'Vehicle saved (demo).');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStore.instance.vehicle == null ? 'Add Vehicle' : 'Edit Vehicle')),
      backgroundColor: AppTheme.skyLight,
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Vehicle Type', prefixIcon: Icon(Icons.category_outlined)),
              items: const [DropdownMenuItem(value: 'Electric Bike', child: Text('Electric Bike')), DropdownMenuItem(value: 'Electric Scooter', child: Text('Electric Scooter'))],
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: 14),
            TextFormField(controller: _brand, decoration: const InputDecoration(labelText: 'Brand', prefixIcon: Icon(Icons.badge_outlined)), validator: (v) => (v == null || v.trim().isEmpty) ? 'Brand is required' : null),
            const SizedBox(height: 14),
            TextFormField(controller: _model, decoration: const InputDecoration(labelText: 'Model', prefixIcon: Icon(Icons.confirmation_number_outlined)), validator: (v) => (v == null || v.trim().isEmpty) ? 'Model is required' : null),
            const SizedBox(height: 14),
            TextFormField(controller: _capacity, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Battery Capacity (kWh)', prefixIcon: Icon(Icons.battery_full), hintText: 'e.g. 1.2'), validator: (v) { final n = double.tryParse((v ?? '').trim()); if (n == null || n <= 0) return 'Enter a valid capacity in kWh'; return null; }),
            const SizedBox(height: 14),
            TextFormField(controller: _voltage, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Battery Voltage (V, optional)', prefixIcon: Icon(Icons.bolt_outlined))),
            const SizedBox(height: 14),
            TextFormField(controller: _consumption, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Energy Consumption (Wh/km, optional)', prefixIcon: Icon(Icons.speed_outlined))),
            const SizedBox(height: 14),
            TextFormField(controller: _maxRange, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Max Estimated Range (km, optional)', prefixIcon: Icon(Icons.route_outlined))),
            const SizedBox(height: 14),
            TextFormField(controller: _connector, decoration: const InputDecoration(labelText: 'Charging Connector / Requirement (optional)', prefixIcon: Icon(Icons.power_outlined), hintText: 'e.g. Type 2, Universal Socket')),
            const SizedBox(height: 18),
            Text('Current Battery: ${_batteryPercent.round()}%', style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)),
            Slider(value: _batteryPercent, min: 0, max: 100, divisions: 100, label: '${_batteryPercent.round()}%', onChanged: (v) => setState(() => _batteryPercent = v)),
          ])),
          const SizedBox(height: 12),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF8E7), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFF3DCA6))), child: const Text('Vehicle information is used for range estimation and compatibility checking. Do not guess specs; enter only what you know.', style: TextStyle(fontSize: 12, color: Color(0xFF7A5A00)))),
          const SizedBox(height: 18),
          SizedBox(height: 50, child: FilledButton(onPressed: _saving ? null : _save, child: _saving ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Save Vehicle'))),
          const SizedBox(height: 10),
          SizedBox(height: 50, child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
        ])),
      )),
    );
  }
}
