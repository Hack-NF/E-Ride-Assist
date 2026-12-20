import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../models/station.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import 'station_details_screen.dart';

class StationsMapScreen extends StatefulWidget {
  const StationsMapScreen({super.key});
  @override
  State<StationsMapScreen> createState() => _StationsMapScreenState();
}

class _StationsMapScreenState extends State<StationsMapScreen> {
  Station? _selected;
  bool _loading = false;
  @override
  void initState() { super.initState(); _selected = AppStore.instance.stations.first; }

  void _searchArea() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _loading = false);
    showAppSnack(context, 'Area refreshed (demo). No live map data.');
  }

  @override
  Widget build(BuildContext context) {
    final stations = AppStore.instance.stations;
    return Scaffold(
      appBar: AppBar(title: const Text('Stations Map')),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: Row(children: [
          OutlinedButton.icon(onPressed: _searchArea, icon: const Icon(Icons.search), label: const Text('Search this area')),
          const SizedBox(width: 8),
          OutlinedButton.icon(onPressed: () { setState(() => _selected = stations.first); showAppSnack(context, 'Recentered to your location (demo).'); }, icon: const Icon(Icons.my_location), label: const Text('Recenter')),
          const Spacer(),
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.list), tooltip: 'List view'),
        ])),
        Expanded(child: Stack(children: [
          Container(
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFDDEFF8), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.borderGrey)),
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: _MapPainter())),
              const Positioned(left: 20, top: 30, child: _MapBadge(label: 'Lahore (demo map)')),
              Positioned(right: 24, top: 40, child: _Marker(label: 'You', color: Colors.blue, selected: false, onTap: () {})),
              Positioned(left: 40, top: 120, child: _Marker(label: 'S1', color: Colors.green, selected: _selected?.id == 's1', onTap: () => setState(() => _selected = stations[0]))),
              Positioned(right: 60, top: 160, child: _Marker(label: 'S2', color: Colors.green, selected: _selected?.id == 's2', onTap: () => setState(() => _selected = stations[1]))),
              Positioned(left: 120, bottom: 120, child: _Marker(label: 'S3', color: Colors.orange, selected: _selected?.id == 's3', onTap: () => setState(() => _selected = stations[2]))),
              Positioned(right: 30, bottom: 70, child: _Marker(label: 'S4', color: Colors.grey, selected: _selected?.id == 's4', onTap: () => setState(() => _selected = stations[3]))),
              if (_loading) const Center(child: CircularProgressIndicator()),
              const Positioned(left: 16, bottom: 16, child: _MapBadge(label: 'Map placeholder (no live map package)')),
            ]),
          ),
        ])),
        if (_selected != null) Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20)), boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, -2))]),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(_selected!.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.darkText))), StatusChip(label: _selected!.operationalStatus, color: statusColor(_selected!.operationalStatus))]),
            const SizedBox(height: 4),
            Text(_selected!.address, style: const TextStyle(color: AppTheme.mutedText)),
            const SizedBox(height: 4),
            Text('${_selected!.distanceKm.toStringAsFixed(1)} km away • Live availability not provided', style: const TextStyle(fontSize: 12, color: AppTheme.mutedText)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: OutlinedButton.icon(onPressed: () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => StationDetailsScreen(stationId: _selected!.id, openDirections: true))); }, icon: const Icon(Icons.directions), label: const Text('Get Directions'))),
              const SizedBox(width: 10),
              Expanded(child: FilledButton(onPressed: () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => StationDetailsScreen(stationId: _selected!.id))); }, child: const Text('View Details'))),
            ])
          ]),
        ),
      ]),
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker({required this.label, required this.color, required this.selected, required this.onTap});
  final String label; final Color color; final bool selected; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: Column(children: [
      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: selected ? AppTheme.darkText : Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: color, width: 2)), child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: selected ? Colors.white : AppTheme.darkText))),
      Icon(Icons.location_on, color: color, size: selected ? 40 : 32),
    ]));
  }
}

class _MapBadge extends StatelessWidget {
  const _MapBadge({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(12)), child: Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.mutedText)));
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFBFD8EA)..strokeWidth = 2..style = PaintingStyle.stroke;
    for (double y = 40; y < size.height; y += 60) { canvas.drawLine(Offset(0, y), Offset(size.width, y), paint); }
    for (double x = 30; x < size.width; x += 70) { canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint); }
    final main = Paint()..color = const Color(0xFFF7FBFF)..strokeWidth = 10..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(size.width*0.2, 0), Offset(size.width*0.5, size.height), main);
    canvas.drawLine(Offset(0, size.height*0.6), Offset(size.width, size.height*0.35), main);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
