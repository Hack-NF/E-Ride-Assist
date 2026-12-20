import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key, required this.bookingId});
  final String bookingId;
  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  bool _checking = false;
  String? _result; // success / failed

  Future<void> _checkIn() async {
    setState(() => _checking = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final b = AppStore.instance.bookings.firstWhere((e) => e.id == widget.bookingId);
    // demo: allow check-in when confirmed
    if (b.status == 'Confirmed') {
      b.checkInStatus = 'Checked in';
      b.status = 'Confirmed';
      AppStore.instance.addNotification(AppNotification(id: 'n${DateTime.now().millisecondsSinceEpoch}', title: 'Check-In Successful', message: 'You checked in for booking ${b.id} at ${b.stationName}.', dateTime: DateTime.now().toString().substring(0,16), category: 'Booking Updates'));
      if (!mounted) return;
      setState(() { _checking = false; _result = 'success'; });
    } else {
      if (!mounted) return;
      setState(() { _checking = false; _result = 'failed'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = AppStore.instance.bookings.firstWhere((e) => e.id == widget.bookingId);
    final canCheckIn = b.status == 'Confirmed' && b.checkInStatus != 'Checked in';
    return Scaffold(
      appBar: AppBar(title: const Text('Check In')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Booking Check-In', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 10),
          KeyValueRow(label: 'Booking ID', value: b.id),
          KeyValueRow(label: 'Station', value: b.stationName),
          KeyValueRow(label: 'Address', value: b.stationAddress),
          KeyValueRow(label: 'Booking time', value: '${b.date} • ${b.timeSlot}'),
          KeyValueRow(label: 'Status', value: b.status),
          KeyValueRow(label: 'Check-in status', value: b.checkInStatus),
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Location verification', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)),
          const SizedBox(height: 6),
          const Text('GPS/location verification is not connected in this demo. Do not assume arrival has been verified.', style: TextStyle(color: AppTheme.mutedText)),
          const SizedBox(height: 10),
          Row(children: [Icon(Icons.location_off_outlined, color: Colors.orange.shade800), const SizedBox(width: 8), const Expanded(child: Text('Verification status: Not available (demo)', style: TextStyle(color: AppTheme.darkText)))]),
        ])),
        const SizedBox(height: 16),
        if (_result == 'success') Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFE9F7EF), borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.check_circle, color: Color(0xFF2E9E6B)), SizedBox(width: 10), Expanded(child: Text('Check-in successful. Your booking status has been updated (demo).'))]))
        else if (_result == 'failed') Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFFDECEC), borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.error, color: Color(0xFFD9534F)), SizedBox(width: 10), Expanded(child: Text('Check-in failed. Booking is not in a check-in eligible state.'))]))
        else if (!canCheckIn) Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFFFF8E7), borderRadius: BorderRadius.circular(12)), child: Text(b.checkInStatus == 'Checked in' ? 'You have already checked in for this booking.' : 'This booking is not eligible for check-in (status: ${b.status}).', style: const TextStyle(color: Color(0xFF7A5A00))))
        else const SizedBox.shrink(),
        const SizedBox(height: 16),
        SizedBox(height: 50, child: FilledButton(onPressed: (!canCheckIn || _checking) ? null : _checkIn, child: _checking ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Check In'))),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Back')),
      ]),
    );
  }
}
