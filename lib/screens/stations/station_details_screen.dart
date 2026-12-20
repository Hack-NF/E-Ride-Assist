import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import '../booking/compatibility_screen.dart';
import '../booking/slot_availability_screen.dart';
import 'report_station_screen.dart';
import 'route_directions_screen.dart';

class StationDetailsScreen extends StatefulWidget {
  const StationDetailsScreen({super.key, required this.stationId, this.openDirections = false});
  final String stationId;
  final bool openDirections;
  @override
  State<StationDetailsScreen> createState() => _StationDetailsScreenState();
}

class _StationDetailsScreenState extends State<StationDetailsScreen> {
  bool _pushed = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.openDirections && !_pushed) {
      _pushed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.push(context, MaterialPageRoute<void>(builder: (_) => RouteDirectionsScreen(stationId: widget.stationId)));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final station = AppStore.instance.stations.where((s) => s.id == widget.stationId).toList();
    if (station.isEmpty) {
      return Scaffold(appBar: AppBar(title: const Text('Station Details')), body: const MessageState(icon: Icons.error_outline, title: 'Station not found', message: 'This station could not be loaded.'));
    }
    final s = station.first;
    return Scaffold(
      appBar: AppBar(title: const Text('Station Details')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(s.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.darkText))),
            StatusChip(label: s.operationalStatus, color: statusColor(s.operationalStatus)),
          ]),
          const SizedBox(height: 6),
          Text(s.address, style: const TextStyle(color: AppTheme.mutedText)),
          const SizedBox(height: 10),
          _mapPreview(),
          const SizedBox(height: 10),
          KeyValueRow(label: 'Distance', value: '${s.distanceKm.toStringAsFixed(1)} km (demo)'),
          KeyValueRow(label: 'Operator', value: s.operatorName.isNotEmpty ? s.operatorName : 'Information not available'),
          KeyValueRow(label: 'Status', value: s.operationalStatus),
          KeyValueRow(label: 'Data source', value: s.dataSource),
          KeyValueRow(label: 'Last updated', value: s.lastUpdated ?? 'Information not available'),
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Charging Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          KeyValueRow(label: 'Connectors', value: s.connectors.isEmpty ? 'Information not available' : s.connectors.join(', ')),
          KeyValueRow(label: 'No. of connectors', value: s.numberOfConnectors?.toString() ?? 'Information not available'),
          KeyValueRow(label: 'Power', value: s.powerKw != null ? '${s.powerKw} kW' : 'Information not available'),
          KeyValueRow(label: 'Charging method', value: s.chargingMethods.isEmpty ? 'Information not available' : s.chargingMethods.join(', ')),
          KeyValueRow(label: 'Pricing', value: s.pricing ?? 'Information not available'),
          KeyValueRow(label: 'Opening hours', value: s.openingHours ?? 'Information not available'),
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Availability', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF8E7), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFF3DCA6))), child: const Row(children: [Icon(Icons.info_outline, color: Color(0xFFB7791F)), SizedBox(width: 10), Expanded(child: Text('Live availability not provided. "Operational" does not mean a connector is currently free.', style: TextStyle(color: Color(0xFF7A5A00))))])),
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 10, children: [
            FilledButton.icon(onPressed: () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => RouteDirectionsScreen(stationId: s.id))); }, icon: const Icon(Icons.directions), label: const Text('Get Directions')),
            OutlinedButton.icon(onPressed: () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CompatibilityScreen(stationId: s.id))); }, icon: const Icon(Icons.fact_check_outlined), label: const Text('Check Compatibility')),
            OutlinedButton.icon(onPressed: () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ReportStationScreen(stationId: s.id))); }, icon: const Icon(Icons.report_problem_outlined), label: const Text('Report Station Status')),
            if (s.bookingSupported)
              OutlinedButton.icon(onPressed: () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => SlotAvailabilityScreen(stationId: s.id))); }, icon: const Icon(Icons.calendar_month_outlined), label: const Text('Check Slot Availability'))
            else
              const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('Online booking is not supported by this station.', style: TextStyle(color: AppTheme.mutedText))),
          ]),
        ])),
      ]),
    );
  }

  Widget _mapPreview() {
    return Container(
      height: 150,
      decoration: BoxDecoration(color: const Color(0xFFDDEFF8), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.borderGrey)),
      child: const Stack(children: [
        Positioned(left: 16, top: 16, child: Icon(Icons.location_on, color: AppTheme.buttonBlue, size: 36)),
        Center(child: Text('Map preview (placeholder)\nLive map integration not connected', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.mutedText))),
      ]),
    );
  }
}
