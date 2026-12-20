import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import '../stations/route_directions_screen.dart';
import 'cancel_booking_screen.dart';
import 'checkin_screen.dart';
import 'booking_release_screen.dart';

class BookingDetailsScreen extends StatefulWidget {
  const BookingDetailsScreen({super.key, required this.bookingId});
  final String bookingId;
  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final b = AppStore.instance.bookings.where((x) => x.id == widget.bookingId).toList();
    if (b.isEmpty) return Scaffold(appBar: AppBar(title: const Text('Booking Details')), body: const MessageState(icon: Icons.error_outline, title: 'Booking not found', message: 'This booking could not be loaded.'));
    final booking = b.first;
    final station = AppStore.instance.stations.where((s) => s.name == booking.stationName).toList();
    final stationId = station.isNotEmpty ? station.first.id : AppStore.instance.stations.first.id;
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Details')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(booking.stationName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText))), StatusChip(label: booking.status, color: statusColor(booking.status))]),
          const SizedBox(height: 6),
          Text(booking.stationAddress, style: const TextStyle(color: AppTheme.mutedText)),
          const Divider(height: 20),
          KeyValueRow(label: 'Booking ID', value: booking.id),
          KeyValueRow(label: 'Vehicle', value: booking.vehicleName),
          KeyValueRow(label: 'Date', value: booking.date),
          KeyValueRow(label: 'Time slot', value: booking.timeSlot),
          KeyValueRow(label: 'Status', value: booking.status),
          KeyValueRow(label: 'Check-in status', value: booking.checkInStatus),
          const KeyValueRow(label: 'Arrival grace', value: '15 minutes after booking start (policy)'),
        ])),
        const SizedBox(height: 12),
        if (booking.status == 'Confirmed') Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFEAF6FD), borderRadius: BorderRadius.circular(12)), child: const Text('Please arrive and check in within 15 minutes of your booking start time. If you do not check in, the booking may be released after confirmation from the booking service.', style: TextStyle(color: AppTheme.darkText, fontSize: 12))),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 10, children: [
          FilledButton.icon(onPressed: () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => RouteDirectionsScreen(stationId: stationId))); }, icon: const Icon(Icons.directions), label: const Text('Get Directions')),
          if (booking.status == 'Confirmed' && booking.checkInStatus != 'Checked in')
            OutlinedButton.icon(onPressed: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CheckInScreen(bookingId: booking.id))); setState(() {}); }, icon: const Icon(Icons.how_to_reg_outlined), label: const Text('Check In')),
          if (booking.status == 'Confirmed' || booking.status == 'Pending')
            OutlinedButton.icon(onPressed: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CancelBookingScreen(bookingId: booking.id))); setState(() {}); }, icon: const Icon(Icons.cancel_outlined), label: const Text('Cancel Booking')),
          OutlinedButton.icon(onPressed: () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => BookingReleaseScreen(bookingId: booking.id))); }, icon: const Icon(Icons.timer_outlined), label: const Text('Release / Grace Status')),
        ]),
      ]),
    );
  }
}
