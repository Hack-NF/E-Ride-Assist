import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';

class CancelBookingScreen extends StatefulWidget {
  const CancelBookingScreen({super.key, required this.bookingId});
  final String bookingId;
  @override
  State<CancelBookingScreen> createState() => _CancelBookingScreenState();
}

class _CancelBookingScreenState extends State<CancelBookingScreen> {
  final _reason = TextEditingController();
  bool _submitting = false;
  String? _result;
  @override
  void dispose() { _reason.dispose(); super.dispose(); }

  Future<void> _cancel() async {
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final b = AppStore.instance.bookings.firstWhere((e) => e.id == widget.bookingId);
    // simulated service confirms cancellation
    b.status = 'Cancelled';
    AppStore.instance.addNotification(AppNotification(id: 'n${DateTime.now().millisecondsSinceEpoch}', title: 'Booking Cancelled', message: 'Booking ${b.id} at ${b.stationName} was cancelled.', dateTime: DateTime.now().toString().substring(0,16), category: 'Booking Cancellation'));
    if (!mounted) return;
    setState(() { _submitting = false; _result = 'Cancelled'; });
  }

  @override
  Widget build(BuildContext context) {
    final b = AppStore.instance.bookings.firstWhere((e) => e.id == widget.bookingId);
    return Scaffold(
      appBar: AppBar(title: const Text('Cancel Booking')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(20), children: [
        if (_result == null) ...[
          SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Cancel this booking?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
            const SizedBox(height: 10),
            KeyValueRow(label: 'Booking ID', value: b.id),
            KeyValueRow(label: 'Station', value: b.stationName),
            KeyValueRow(label: 'Date & time', value: '${b.date} • ${b.timeSlot}'),
            const SizedBox(height: 10),
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFDECEC), borderRadius: BorderRadius.circular(10)), child: const Text('If you cancel, this slot request will be cancelled. Cancellation takes effect only after the booking service confirms it (simulated here).', style: TextStyle(color: Color(0xFF8A1F1F), fontSize: 12))),
          ])),
          const SizedBox(height: 12),
          SectionCard(child: TextField(controller: _reason, maxLines: 3, decoration: const InputDecoration(labelText: 'Reason for cancellation (optional)', alignLabelWithHint: true))),
          const SizedBox(height: 18),
          SizedBox(height: 50, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD9534F)), onPressed: _submitting ? null : _cancel, child: _submitting ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Confirm Cancellation'))),
          const SizedBox(height: 10),
          SizedBox(height: 50, child: OutlinedButton(onPressed: _submitting ? null : () => Navigator.pop(context), child: const Text('Keep Booking'))),
        ] else ...[
          SectionCard(child: Column(children: [
            const Icon(Icons.cancel, color: Color(0xFFD9534F), size: 64),
            const SizedBox(height: 10),
            const Text('Booking Cancelled', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFFD9534F))),
            const SizedBox(height: 8),
            Text('Booking ${b.id} cancellation confirmed (demo).', style: const TextStyle(color: AppTheme.mutedText), textAlign: TextAlign.center),
          ])),
          const SizedBox(height: 16),
          SizedBox(height: 50, child: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Booking Details'))),
        ]
      ]),
    );
  }
}
