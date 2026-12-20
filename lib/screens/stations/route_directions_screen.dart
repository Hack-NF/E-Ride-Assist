import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';

class RouteDirectionsScreen extends StatelessWidget {
  const RouteDirectionsScreen({super.key, required this.stationId});
  final String stationId;
  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance.stations.firstWhere((e) => e.id == stationId);
    return Scaffold(
      appBar: AppBar(title: const Text('Route & Directions')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          height: 240,
          decoration: BoxDecoration(color: const Color(0xFFDDEFF8), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.borderGrey)),
          child: Stack(children: [
            Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _RoutePainter()))),
            const Positioned(left: 20, bottom: 50, child: _Pin(label: 'You', color: Colors.blue)),
            Positioned(right: 24, top: 40, child: _Pin(label: 'Station', color: Colors.green)),
            Positioned(right: 12, top: 12, child: IconButton(onPressed: () { showAppSnack(context, 'Recentered (demo).'); }, icon: const Icon(Icons.my_location), tooltip: 'Recenter', style: IconButton.styleFrom(backgroundColor: Colors.white))),
            const Positioned(left: 12, top: 12, child: _Badge('Route placeholder - navigation not connected')),
          ]),
        ),
        const SizedBox(height: 14),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Route Overview', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 10),
          KeyValueRow(label: 'Starting location', value: 'Your current location (demo)'),
          KeyValueRow(label: 'Destination', value: s.name),
          KeyValueRow(label: 'Address', value: s.address),
          KeyValueRow(label: 'Distance', value: '${s.distanceKm.toStringAsFixed(1)} km (approx, demo)'),
          KeyValueRow(label: 'Est. travel time', value: 'Not available (no routing integration)'),
        ])),
        const SizedBox(height: 14),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF8E7), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFF3DCA6))), child: const Text('Actual navigation is not connected yet. Distance is from sample station data; travel time is not calculated.', style: TextStyle(color: Color(0xFF7A5A00), fontSize: 12))),
        const SizedBox(height: 16),
        SizedBox(height: 50, child: FilledButton.icon(onPressed: () { showAppSnack(context, 'Navigation integration not connected. This is a demo route screen.'); }, icon: const Icon(Icons.navigation_outlined), label: const Text('Get Directions'))),
        const SizedBox(height: 10),
        SizedBox(height: 50, child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Back'))),
      ]),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.label, required this.color});
  final String label; final Color color;
  @override
  Widget build(BuildContext context) {
    return Column(children: [Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: color)), child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))), Icon(Icons.location_on, color: color, size: 38)]);
  }
}
class _Badge extends StatelessWidget {
  const _Badge(this.text); final String text;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(10)), child: Text(text, style: const TextStyle(fontSize: 10, color: AppTheme.mutedText)));
}
class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = const Color(0xFFBFD8EA)..strokeWidth = 1.5;
    for (double y = 30; y < size.height; y += 50) { canvas.drawLine(Offset(0, y), Offset(size.width, y), grid); }
    for (double x = 30; x < size.width; x += 60) { canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid); }
    final route = Paint()..color = AppTheme.buttonBlue..strokeWidth = 5..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(50, size.height - 70)..lineTo(90, size.height - 100)..lineTo(140, size.height - 90)..lineTo(190, 130)..lineTo(size.width - 70, 90);
    canvas.drawPath(path, route);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
