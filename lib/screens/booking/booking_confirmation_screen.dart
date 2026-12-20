import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import 'booking_details_screen.dart';

class BookingConfirmationScreen extends StatefulWidget {
  const BookingConfirmationScreen({super.key, required this.stationId, required this.date, required this.timeSlot});
  final String stationId;
  final DateTime date;
  final String timeSlot;
  @override
  State<BookingConfirmationScreen> createState() => _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  bool _submitting = false;
  String? _resultStatus;
  String? _bookingId;

  String get _dateStr => '${widget.date.year}-${widget.date.month.toString().padLeft(2,'0')}-${widget.date.day.toString().padLeft(2,'0')}';

  Future<void> _confirm() async {
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    // Simulate a booking service response (demo): confirm it.
    final store = AppStore.instance;
    final s = store.stations.firstWhere((e) => e.id == widget.stationId);
    final v = store.vehicle;
    final id = 'BK-${10000 + store.bookings.length + 25}';
    final b = Booking(id: id, stationName: s.name, stationAddress: s.address, vehicleName: v?.displayName ?? 'Unknown vehicle', date: _dateStr, timeSlot: widget.timeSlot, status: 'Confirmed', checkInStatus: 'Not checked in');
    store.addBooking(b);
    store.addNotification(AppNotification(id: 'n${DateTime.now().millisecondsSinceEpoch}', title: 'Booking Confirmed', message: 'Booking $id at ${s.name} confirmed for $_dateStr, ${widget.timeSlot}.', dateTime: DateTime.now().toString().substring(0,16), category: 'Booking Confirmation'));
    if (!mounted) return;
    setState(() { _submitting = false; _resultStatus = 'Confirmed'; _bookingId = id; });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance.stations.firstWhere((e) => e.id == widget.stationId);
    final v = AppStore.instance.vehicle;
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(20), children: [
        if (_resultStatus == null) ...[
          SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Review Booking', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
            const SizedBox(height: 10),
            KeyValueRow(label: 'Station', value: s.name),
            KeyValueRow(label: 'Address', value: s.address),
            KeyValueRow(label: 'Vehicle', value: v?.displayName ?? 'No vehicle'),
            KeyValueRow(label: 'Date', value: _dateStr),
            KeyValueRow(label: 'Time slot', value: widget.timeSlot),
            const KeyValueRow(label: 'Duration', value: '30 minutes (demo)'),
            const KeyValueRow(label: 'Booking type', value: 'Demonstration / simulated confirmation'),
          ])),
          const SizedBox(height: 12),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF8E7), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFF3DCA6))), child: const Text('This is a demo booking flow. No real reservation is made with the station. The status will be shown as Confirmed only after the simulated booking response.', style: TextStyle(color: Color(0xFF7A5A00), fontSize: 12))),
          const SizedBox(height: 18),
          SizedBox(height: 50, child: FilledButton(onPressed: _submitting ? null : _confirm, child: _submitting ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Confirm Booking'))),
          const SizedBox(height: 10),
          SizedBox(height: 50, child: OutlinedButton(onPressed: _submitting ? null : () => Navigator.pop(context), child: const Text('Edit Selection'))),
          const SizedBox(height: 10),
          TextButton(onPressed: _submitting ? null : () => Navigator.popUntil(context, (r) => r.isFirst), child: const Center(child: Text('Cancel'))),
        ] else ...[
          SectionCard(child: Column(children: [
            Icon(_resultStatus == 'Confirmed' ? Icons.check_circle : Icons.error, color: statusColor(_resultStatus!), size: 64),
            const SizedBox(height: 10),
            Text('Booking $_resultStatus', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: statusColor(_resultStatus!))),
            const SizedBox(height: 8),
            Text('Booking ID: $_bookingId', style: const TextStyle(color: AppTheme.mutedText)),
            const SizedBox(height: 8),
            Text('${s.name}\n$_dateStr • ${widget.timeSlot}', textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.darkText)),
            const SizedBox(height: 10),
            const Text('Status returned by simulated booking service (demo).', style: TextStyle(fontSize: 12, color: AppTheme.mutedText)),
          ])),
          const SizedBox(height: 16),
          SizedBox(height: 50, child: FilledButton(onPressed: () { Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => BookingDetailsScreen(bookingId: _bookingId!))); }, child: const Text('View Booking Details'))),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: () => Navigator.popUntil(context, (r) => r.isFirst), child: const Text('Back to Home')),
        ],
      ]),
    );
  }
}
