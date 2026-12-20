import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';

class BookingReleaseScreen extends StatelessWidget {
  const BookingReleaseScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final b = AppStore.instance.bookings.firstWhere((e) => e.id == bookingId);
    final isCheckedIn = b.checkInStatus == 'Checked in';
    final isCancelled = b.status == 'Cancelled';
    final isConfirmed = b.status == 'Confirmed';
    String status;
    Color color;
    String explanation;
    if (isCheckedIn) {
      status = 'Checked In';
      color = const Color(0xFF2E9E6B);
      explanation = 'You have checked in. The booking is active and will not be released.';
    } else if (isCancelled) {
      status = 'Booking Released / Cancelled';
      color = AppTheme.mutedText;
      explanation = 'This booking is cancelled. Release/cancellation is recorded as confirmed by the booking service (demo).';
    } else if (isConfirmed) {
      status = 'Waiting for Arrival';
      color = const Color(0xFFF0A23A);
      explanation = 'Your booking is confirmed. You have a 15-minute arrival grace period after the booking start time. If you do not check in, the booking may be released only after confirmation from the booking service.';
    } else {
      status = 'Not applicable';
      color = AppTheme.mutedText;
      explanation = 'Automatic release applies to confirmed bookings that are not checked in.';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Release Status')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Automatic Release / Grace Period', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 10),
          KeyValueRow(label: 'Booking ID', value: b.id),
          KeyValueRow(label: 'Station', value: b.stationName),
          KeyValueRow(label: 'Booking time', value: '${b.date} • ${b.timeSlot}'),
          const KeyValueRow(label: 'Grace period', value: '15 minutes after start time'),
          KeyValueRow(label: 'Check-in status', value: b.checkInStatus),
          const SizedBox(height: 10),
          Row(children: [const Text('Release status: ', style: TextStyle(color: AppTheme.mutedText)), Flexible(child: StatusChip(label: status, color: color))]),
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('What this means', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          Text(explanation, style: const TextStyle(color: AppTheme.darkText, height: 1.4)),
        ])),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF8E7), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFF3DCA6))), child: const Text('No automatic release timer is running in this demo. A booking is considered released only after confirmation from the booking service. This screen shows policy/status information, not a live countdown.', style: TextStyle(color: Color(0xFF7A5A00), fontSize: 12))),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('Possible statuses', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)),
          SizedBox(height: 8),
          Text('• Waiting for Arrival\n• Checked In\n• Grace Period Expired\n• Release Requested\n• Booking Released\n• Release Failed', style: TextStyle(color: AppTheme.mutedText, height: 1.5)),
        ])),
      ]),
    );
  }
}
