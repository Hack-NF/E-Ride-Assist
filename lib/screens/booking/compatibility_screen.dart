import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import '../vehicle/vehicle_profile_screen.dart';

class CompatibilityScreen extends StatefulWidget {
  const CompatibilityScreen({super.key, required this.stationId});
  final String stationId;
  @override
  State<CompatibilityScreen> createState() => _CompatibilityScreenState();
}

class _CompatibilityScreenState extends State<CompatibilityScreen> {
  bool _checked = false;
  bool _loading = false;
  String _result = '';
  String _reason = '';
  Color _color = Colors.grey;

  Future<void> _check() async {
    setState(() { _loading = true; });
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final v = AppStore.instance.vehicle;
    final s = AppStore.instance.stations.firstWhere((e) => e.id == widget.stationId);
    String result; String reason; Color color;
    if (v == null) {
      result = 'Not Verified'; color = const Color(0xFFF0A23A);
      reason = 'No vehicle profile is saved. Add your vehicle connector/charging requirements to check compatibility.';
    } else if (v.connectorRequirement == null || v.connectorRequirement!.trim().isEmpty) {
      result = 'Not Verified'; color = const Color(0xFFF0A23A);
      reason = 'Your vehicle connector/charging requirement is missing. Update your vehicle profile to compare it with station connectors.';
    } else if (s.connectors.isEmpty) {
      result = 'Not Verified'; color = const Color(0xFFF0A23A);
      reason = 'The station does not provide connector information. Compatibility cannot be confirmed.';
    } else {
      final req = v.connectorRequirement!.toLowerCase();
      final match = s.connectors.where((c) => req.contains(c.toLowerCase()) || c.toLowerCase().contains(req) || req.contains('universal')).toList();
      if (match.isNotEmpty) {
        result = 'Compatible (based on available info)'; color = const Color(0xFF2E9E6B);
        reason = 'Compared vehicle requirement "${v.connectorRequirement}" with station connector(s) ${s.connectors.join(", ")}. Matching connector: ${match.join(", ")}. This is based on user-provided/demo data, not a manufacturer certification.';
      } else {
        result = 'Not Compatible'; color = const Color(0xFFD9534F);
        reason = 'Compared vehicle requirement "${v.connectorRequirement}" with station connector(s) ${s.connectors.join(", ")}. No matching connector was found.';
      }
    }
    if (!mounted) return;
    setState(() { _loading = false; _checked = true; _result = result; _reason = reason; _color = color; });
  }

  @override
  Widget build(BuildContext context) {
    final v = AppStore.instance.vehicle;
    final s = AppStore.instance.stations.firstWhere((e) => e.id == widget.stationId);
    return Scaffold(
      appBar: AppBar(title: const Text('Compatibility Check')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Selected Vehicle', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          if (v == null) const Text('No vehicle selected/saved.', style: TextStyle(color: AppTheme.mutedText))
          else ...[
            KeyValueRow(label: 'Vehicle', value: v.displayName),
            KeyValueRow(label: 'Type', value: v.type),
            KeyValueRow(label: 'Battery', value: '${v.batteryCapacityKwh.toStringAsFixed(2)} kWh'),
            KeyValueRow(label: 'Connector req.', value: v.connectorRequirement ?? 'Not provided'),
          ],
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Selected Charging Station', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          KeyValueRow(label: 'Station', value: s.name),
          KeyValueRow(label: 'Connectors', value: s.connectors.isEmpty ? 'Information not available' : s.connectors.join(', ')),
          KeyValueRow(label: 'Power', value: s.powerKw != null ? '${s.powerKw} kW' : 'Information not available'),
          KeyValueRow(label: 'Charging method', value: s.chargingMethods.isEmpty ? 'Information not available' : s.chargingMethods.join(', ')),
        ])),
        const SizedBox(height: 16),
        SizedBox(height: 50, child: FilledButton.icon(onPressed: _loading ? null : _check, icon: const Icon(Icons.fact_check), label: _loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Check Compatibility'))),
        const SizedBox(height: 14),
        if (_checked) SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(_result.startsWith('Compatible') ? Icons.check_circle : (_result == 'Not Compatible' ? Icons.cancel : Icons.help), color: _color), const SizedBox(width: 8), Expanded(child: Text(_result, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _color)))]),
          const SizedBox(height: 10),
          Text(_reason, style: const TextStyle(color: AppTheme.darkText, height: 1.4)),
        ])),
        const SizedBox(height: 14),
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Station Details')),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () { Navigator.pop(context); }, child: const Text('Find Another Station')),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const VehicleProfileScreen())); setState(() {}); }, child: const Text('Update Vehicle Profile')),
        const SizedBox(height: 10),
        const Text('Note: A green "Compatible" result is shown only when both vehicle requirement and station connector information are available and match. Otherwise the result is Not Verified/Not Compatible.', style: TextStyle(fontSize: 12, color: AppTheme.mutedText)),
      ]),
    );
  }
}
