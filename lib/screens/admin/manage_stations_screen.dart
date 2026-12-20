import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../models/station.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';

class ManageStationsScreen extends StatefulWidget {
  const ManageStationsScreen({super.key});
  @override
  State<ManageStationsScreen> createState() => _ManageStationsScreenState();
}

class _ManageStationsScreenState extends State<ManageStationsScreen> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final items = AppStore.instance.stations.where((s) { final q=_q.toLowerCase(); return q.isEmpty || s.name.toLowerCase().contains(q) || s.address.toLowerCase().contains(q); }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Station Records')),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _openForm(), icon: const Icon(Icons.add), label: const Text('Add Station')),
      backgroundColor: AppTheme.skyLight,
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(16), child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search by name or location'), onChanged: (v) => setState(() => _q = v))),
        Expanded(child: items.isEmpty ? const MessageState(icon: Icons.ev_station, title: 'No stations', message: 'No station records match your search.') : ListView.separated(padding: const EdgeInsets.fromLTRB(16,0,16,90), itemCount: items.length, separatorBuilder: (_, index) => const SizedBox(height: 10), itemBuilder: (context, i) {
          final s = items[i];
          return SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.darkText))), StatusChip(label: s.operationalStatus, color: statusColor(s.operationalStatus))]),
            const SizedBox(height: 4),
            Text(s.address, style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
            const SizedBox(height: 4),
            Text('Operator: ${s.operatorName} • ${s.connectors.isEmpty ? "Connectors N/A" : s.connectors.join(", ")}', style: const TextStyle(fontSize: 12, color: AppTheme.mutedText)),
            const SizedBox(height: 8),
            Row(children: [
              OutlinedButton.icon(onPressed: () => _openForm(station: s), icon: const Icon(Icons.edit_outlined, size: 18), label: const Text('Edit')),
              const SizedBox(width: 8),
              TextButton(onPressed: () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => _StationPreview(station: s))); }, child: const Text('View')),
            ])
          ]));
        })),
      ]),
    );
  }

  Future<void> _openForm({Station? station}) async {
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => StationFormScreen(station: station)));
    setState(() {});
  }
}

class StationFormScreen extends StatefulWidget {
  const StationFormScreen({super.key, this.station});
  final Station? station;
  @override
  State<StationFormScreen> createState() => _StationFormScreenState();
}

class _StationFormScreenState extends State<StationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _lat;
  late final TextEditingController _lng;
  late final TextEditingController _operator;
  late final TextEditingController _connectors;
  late final TextEditingController _num;
  late final TextEditingController _power;
  late final TextEditingController _methods;
  late final TextEditingController _pricing;
  late final TextEditingController _hours;
  String _status = 'Operational';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final s = widget.station;
    _name = TextEditingController(text: s?.name ?? '');
    _address = TextEditingController(text: s?.address ?? '');
    _lat = TextEditingController(text: s?.latitude?.toString() ?? '');
    _lng = TextEditingController(text: s?.longitude?.toString() ?? '');
    _operator = TextEditingController(text: s?.operatorName ?? '');
    _connectors = TextEditingController(text: s?.connectors.join(', ') ?? '');
    _num = TextEditingController(text: s?.numberOfConnectors?.toString() ?? '');
    _power = TextEditingController(text: s?.powerKw?.toString() ?? '');
    _methods = TextEditingController(text: s?.chargingMethods.join(', ') ?? '');
    _pricing = TextEditingController(text: s?.pricing ?? '');
    _hours = TextEditingController(text: s?.openingHours ?? '');
    _status = s?.operationalStatus ?? 'Operational';
  }
  @override
  void dispose() { for (final c in [_name,_address,_lat,_lng,_operator,_connectors,_num,_power,_methods,_pricing,_hours]) { c.dispose(); } super.dispose(); }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final connectors = _connectors.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final methods = _methods.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final store = AppStore.instance;
    if (widget.station == null) {
      store.stations.add(Station(id: 's${DateTime.now().millisecondsSinceEpoch}', name: _name.text.trim(), address: _address.text.trim(), distanceKm: 0.0, operationalStatus: _status, operatorName: _operator.text.trim(), dataSource: 'Admin-managed (demo/local)', lastUpdated: DateTime.now().toString().substring(0,16), connectors: connectors, chargingMethods: methods, powerKw: int.tryParse(_power.text.trim()), numberOfConnectors: int.tryParse(_num.text.trim()), pricing: _pricing.text.trim().isEmpty ? null : _pricing.text.trim(), openingHours: _hours.text.trim().isEmpty ? null : _hours.text.trim(), latitude: double.tryParse(_lat.text.trim()), longitude: double.tryParse(_lng.text.trim())));
    } else {
      final idx = store.stations.indexWhere((s) => s.id == widget.station!.id);
      if (idx != -1) {
        store.stations[idx] = widget.station!.copyWith(name: _name.text.trim(), address: _address.text.trim(), operationalStatus: _status, operatorName: _operator.text.trim(), connectors: connectors, chargingMethods: methods, powerKw: int.tryParse(_power.text.trim()), numberOfConnectors: int.tryParse(_num.text.trim()), pricing: _pricing.text.trim().isEmpty ? null : _pricing.text.trim(), openingHours: _hours.text.trim().isEmpty ? null : _hours.text.trim(), latitude: double.tryParse(_lat.text.trim()), longitude: double.tryParse(_lng.text.trim()), lastUpdated: DateTime.now().toString().substring(0,16));
      }
    }
    if (!mounted) return;
    setState(() => _saving = false);
    showAppSnack(context, 'Station record saved (local demo).');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.station == null ? 'Add Station' : 'Edit Station')),
      backgroundColor: AppTheme.skyLight,
      body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Form(key: _formKey, child: Column(children: [
        SectionCard(child: Column(children: [
          TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Station Name *'), validator: (v) => (v==null||v.trim().isEmpty)?'Required':null),
          const SizedBox(height: 12),
          TextFormField(controller: _address, decoration: const InputDecoration(labelText: 'Address *'), validator: (v) => (v==null||v.trim().isEmpty)?'Required':null),
          const SizedBox(height: 12),
          Row(children: [Expanded(child: TextFormField(controller: _lat, decoration: const InputDecoration(labelText: 'Latitude (optional)'), keyboardType: TextInputType.number)), const SizedBox(width: 10), Expanded(child: TextFormField(controller: _lng, decoration: const InputDecoration(labelText: 'Longitude (optional)'), keyboardType: TextInputType.number))]),
          const SizedBox(height: 12),
          TextFormField(controller: _operator, decoration: const InputDecoration(labelText: 'Operator Name')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(initialValue: _status, decoration: const InputDecoration(labelText: 'Operational Status'), items: const [DropdownMenuItem(value:'Operational',child:Text('Operational')),DropdownMenuItem(value:'Planned',child:Text('Planned')),DropdownMenuItem(value:'Temporarily Unavailable',child:Text('Temporarily Unavailable')),DropdownMenuItem(value:'Unknown',child:Text('Unknown'))], onChanged: (v)=>setState(()=>_status=v??_status)),
          const SizedBox(height: 12),
          TextFormField(controller: _connectors, decoration: const InputDecoration(labelText: 'Connector Types (comma separated)')),
          const SizedBox(height: 12),
          Row(children: [Expanded(child: TextFormField(controller: _num, decoration: const InputDecoration(labelText: 'No. of Connectors'), keyboardType: TextInputType.number)), const SizedBox(width: 10), Expanded(child: TextFormField(controller: _power, decoration: const InputDecoration(labelText: 'Power (kW)'), keyboardType: TextInputType.number))]),
          const SizedBox(height: 12),
          TextFormField(controller: _methods, decoration: const InputDecoration(labelText: 'Charging Methods (comma separated)')),
          const SizedBox(height: 12),
          TextFormField(controller: _pricing, decoration: const InputDecoration(labelText: 'Cost / Pricing')),
          const SizedBox(height: 12),
          TextFormField(controller: _hours, decoration: const InputDecoration(labelText: 'Opening Hours')),
        ])),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFEAF6FD), borderRadius: BorderRadius.circular(10)), child: const Text('This saves to local demo data. It does not modify Open Charge Map or any external source. Admin-managed records should be distinguished from external source data.', style: TextStyle(fontSize: 12, color: AppTheme.darkText))),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, height: 50, child: FilledButton(onPressed: _saving ? null : _save, child: _saving ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Save Changes'))),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, height: 50, child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
      ]))),
    );
  }
}

class _StationPreview extends StatelessWidget {
  const _StationPreview({required this.station});
  final Station station;
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Station Record')), body: ListView(padding: const EdgeInsets.all(20), children: [SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(station.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
      const SizedBox(height: 8),
      KeyValueRow(label: 'Address', value: station.address),
      KeyValueRow(label: 'Operator', value: station.operatorName),
      KeyValueRow(label: 'Status', value: station.operationalStatus),
      KeyValueRow(label: 'Connectors', value: station.connectors.isEmpty ? 'N/A' : station.connectors.join(', ')),
      KeyValueRow(label: 'Pricing', value: station.pricing ?? 'N/A'),
      KeyValueRow(label: 'Source', value: station.dataSource),
      KeyValueRow(label: 'Last updated', value: station.lastUpdated ?? 'N/A'),
    ]))]));
  }
}
