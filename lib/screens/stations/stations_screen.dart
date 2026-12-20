import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../models/station.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import 'station_details_screen.dart';
import 'stations_map_screen.dart';

class StationsScreen extends StatefulWidget {
  const StationsScreen({super.key});
  @override
  State<StationsScreen> createState() => _StationsScreenState();
}

class _StationsScreenState extends State<StationsScreen> {
  final _search = TextEditingController();
  bool _loading = true;
  String? _error;
  // filters
  double _maxDistance = 100;
  String _status = 'All';
  String _connector = 'All';
  String _cost = 'All';
  String _compat = 'All';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() { _loading = false; });
  }

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  List<Station> get _filtered {
    final q = _search.text.trim().toLowerCase();
    return AppStore.instance.stations.where((s) {
      final matchQ = q.isEmpty || s.name.toLowerCase().contains(q) || s.address.toLowerCase().contains(q);
      final matchD = s.distanceKm <= _maxDistance;
      final matchS = _status == 'All' || s.operationalStatus == _status;
      final matchC = _connector == 'All' || s.connectors.contains(_connector);
      final matchCost = _cost == 'All' || (s.pricing ?? 'Unknown').toLowerCase().contains(_cost.toLowerCase()) || (_cost == 'Unknown' && (s.pricing == null || s.pricing!.toLowerCase() == 'unknown'));
      final matchCompat = _compat == 'All' || _compat == 'Not verified' || _compat == 'Show all';
      // compatibility only verified when vehicle connector requirement matches and is known
      if (_compat == 'Compatible') {
        final v = AppStore.instance.vehicle;
        if (v == null || v.connectorRequirement == null || v.connectorRequirement!.isEmpty) return false;
        final req = v.connectorRequirement!.toLowerCase();
        final ok = s.connectors.any((c) => req.contains(c.toLowerCase()) || c.toLowerCase().contains(req));
        if (!ok) return false;
      }
      return matchQ && matchD && matchS && matchC && matchCost && matchCompat;
    }).toList();
  }

  void _openFilters() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(context: context, isScrollControlled: true, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (c) => _FiltersSheet(maxDistance: _maxDistance, status: _status, connector: _connector, cost: _cost, compat: _compat));
    if (result != null) {
      setState(() {
        _maxDistance = result['maxDistance'] as double;
        _status = result['status'] as String;
        _connector = result['connector'] as String;
        _cost = result['cost'] as String;
        _compat = result['compat'] as String;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Text('Charging Stations', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.darkText))),
          IconButton(onPressed: () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const StationsMapScreen())); }, icon: const Icon(Icons.map_outlined), tooltip: 'Map view'),
        ]),
        const SizedBox(height: 4),
        const Row(children: [Icon(Icons.my_location, size: 16, color: AppTheme.buttonBlue), SizedBox(width: 4), Text('Lahore, Pakistan (demo location)', style: TextStyle(color: AppTheme.mutedText, fontSize: 12))]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: TextField(controller: _search, decoration: const InputDecoration(hintText: 'Search station name or location', prefixIcon: Icon(Icons.search)), onChanged: (_) => setState(() {}))),
          const SizedBox(width: 8),
          Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.borderGrey)), child: IconButton(onPressed: _openFilters, icon: const Icon(Icons.tune, color: AppTheme.primaryNavy), tooltip: 'Filters')),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          _viewChip('List View', true, () {}),
          const SizedBox(width: 8),
          _viewChip('Map View', false, () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const StationsMapScreen())); }),
          const Spacer(),
          Text('${items.length} result(s)', style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
        ]),
      ])),
      const SizedBox(height: 8),
      Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? MessageState(icon: Icons.error_outline, title: 'Could not load stations', message: _error!, actionLabel: 'Retry', onAction: _load)
              : items.isEmpty
                  ? MessageState(icon: Icons.search_off, title: 'No stations found', message: 'Try adjusting your search or filters.', actionLabel: 'Reset filters', onAction: () { setState(() { _search.clear(); _maxDistance = 100; _status = 'All'; _connector = 'All'; _cost = 'All'; _compat = 'All'; }); })
                  : RefreshIndicator(onRefresh: _load, child: ListView.separated(padding: const EdgeInsets.fromLTRB(20, 4, 20, 20), itemCount: items.length, separatorBuilder: (_, index) => const SizedBox(height: 10), itemBuilder: (context, i) => _StationCard(station: items[i])))),
    ]);
  }

  Widget _viewChip(String label, bool selected, VoidCallback onTap) {
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: selected ? AppTheme.buttonBlue : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: selected ? AppTheme.buttonBlue : AppTheme.borderGrey)), child: Text(label, style: TextStyle(color: selected ? Colors.white : AppTheme.darkText, fontWeight: FontWeight.w600, fontSize: 12))));
  }
}

class _StationCard extends StatelessWidget {
  const _StationCard({required this.station});
  final Station station;
  @override
  Widget build(BuildContext context) {
    final color = station.operationalStatus == 'Operational' ? const Color(0xFF2E9E6B) : (station.operationalStatus == 'Planned' ? const Color(0xFFF0A23A) : AppTheme.mutedText);
    return InkWell(onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => StationDetailsScreen(stationId: station.id))), borderRadius: BorderRadius.circular(18), child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppTheme.borderGrey)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Text(station.name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.darkText, fontSize: 15))), StatusChip(label: station.operationalStatus, color: color)]),
        const SizedBox(height: 4),
        Text(station.address, style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
        const SizedBox(height: 8),
        Wrap(spacing: 10, runSpacing: 6, children: [
          _meta(Icons.place_outlined, '${station.distanceKm.toStringAsFixed(1)} km'),
          _meta(Icons.power_outlined, station.connectors.isEmpty ? 'Connectors: N/A' : station.connectors.join(', ')),
          if (station.powerKw != null) _meta(Icons.bolt, '${station.powerKw} kW'),
        ]),
        const SizedBox(height: 6),
        Text('Live availability not provided.', style: TextStyle(fontSize: 12, color: Colors.orange.shade800, fontStyle: FontStyle.italic)),
        const SizedBox(height: 8),
        Row(children: [
          OutlinedButton.icon(onPressed: () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => StationDetailsScreen(stationId: station.id, openDirections: true))); }, icon: const Icon(Icons.directions_outlined, size: 18), label: const Text('Directions')),
          const SizedBox(width: 8),
          FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => StationDetailsScreen(stationId: station.id))), child: const Text('View Details')),
        ])
      ]),
    ));
  }
  Widget _meta(IconData icon, String text) => Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 14, color: AppTheme.mutedText), const SizedBox(width: 4), Text(text, style: const TextStyle(fontSize: 12, color: AppTheme.mutedText))]);
}

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet({required this.maxDistance, required this.status, required this.connector, required this.cost, required this.compat});
  final double maxDistance; final String status; final String connector; final String cost; final String compat;
  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}
class _FiltersSheetState extends State<_FiltersSheet> {
  late double _maxDistance; late String _status; late String _connector; late String _cost; late String _compat;
  @override
  void initState() { super.initState(); _maxDistance = widget.maxDistance; _status = widget.status; _connector = widget.connector; _cost = widget.cost; _compat = widget.compat; }
  @override
  Widget build(BuildContext context) {
    final connectors = <String>{'All', for (final s in AppStore.instance.stations) ...s.connectors}.toList();
    return Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom), child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)))),
      const SizedBox(height: 12),
      const Text('Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
      const SizedBox(height: 14),
      const Text('Distance', style: TextStyle(fontWeight: FontWeight.w700)),
      Wrap(spacing: 8, children: [for (final d in [5.0,10.0,20.0,100.0]) ChoiceChip(label: Text(d==100?'Any': 'Within ${d.toInt()} km'), selected: _maxDistance==d, onSelected: (_) => setState(()=>_maxDistance=d))]),
      const SizedBox(height: 12),
      const Text('Vehicle Compatibility', style: TextStyle(fontWeight: FontWeight.w700)),
      Wrap(spacing: 8, children: [for (final v in ['All','Compatible','Not verified','Show all']) ChoiceChip(label: Text(v), selected: _compat==v, onSelected: (_) => setState(()=>_compat=v))]),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(initialValue: _status, decoration: const InputDecoration(labelText: 'Station Status'), items: const [DropdownMenuItem(value:'All',child:Text('All')),DropdownMenuItem(value:'Operational',child:Text('Operational')),DropdownMenuItem(value:'Planned',child:Text('Planned')),DropdownMenuItem(value:'Unknown',child:Text('Unknown'))], onChanged: (v)=>setState(()=>_status=v??'All')),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(initialValue: connectors.contains(_connector)?_connector:'All', decoration: const InputDecoration(labelText: 'Connector Type'), items: connectors.map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(), onChanged: (v)=>setState(()=>_connector=v??'All')),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(initialValue: _cost, decoration: const InputDecoration(labelText: 'Cost'), items: const [DropdownMenuItem(value:'All',child:Text('All')),DropdownMenuItem(value:'Free',child:Text('Free')),DropdownMenuItem(value:'Paid',child:Text('Paid')),DropdownMenuItem(value:'Unknown',child:Text('Unknown'))], onChanged: (v)=>setState(()=>_cost=v??'All')),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: OutlinedButton(onPressed: () { setState(() { _maxDistance=100; _status='All'; _connector='All'; _cost='All'; _compat='All'; }); }, child: const Text('Reset Filters'))),
        const SizedBox(width: 10),
        Expanded(child: FilledButton(onPressed: () { Navigator.pop(context, {'maxDistance':_maxDistance,'status':_status,'connector':_connector,'cost':_cost,'compat':_compat}); }, child: const Text('Apply Filters'))),
      ])
    ])));
  }
}
