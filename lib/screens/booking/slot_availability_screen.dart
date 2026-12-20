import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import 'booking_confirmation_screen.dart';

class SlotAvailabilityScreen extends StatefulWidget {
  const SlotAvailabilityScreen({super.key, required this.stationId});
  final String stationId;
  @override
  State<SlotAvailabilityScreen> createState() => _SlotAvailabilityScreenState();
}

class _SlotAvailabilityScreenState extends State<SlotAvailabilityScreen> {
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  String? _selectedSlot;
  bool _loading = false;
  // demo slots
  final List<Map<String, String>> _slots = const [
    {'time': '09:00 AM - 09:30 AM', 'status': 'Available'},
    {'time': '09:30 AM - 10:00 AM', 'status': 'Booked'},
    {'time': '10:00 AM - 10:30 AM', 'status': 'Available'},
    {'time': '10:30 AM - 11:00 AM', 'status': 'Unavailable'},
    {'time': '11:00 AM - 11:30 AM', 'status': 'Available'},
    {'time': '11:30 AM - 12:00 PM', 'status': 'Booked'},
  ];

  Future<void> _pickDate() async {
    final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 30)));
    if (picked != null) setState(() { _date = picked; _selectedSlot = null; });
  }

  Future<void> _refresh() async {
    setState(() { _loading = true; _selectedSlot = null; });
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _loading = false);
    showAppSnack(context, 'Slots refreshed (demo data).');
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance.stations.firstWhere((e) => e.id == widget.stationId);
    final v = AppStore.instance.vehicle;
    final supported = s.bookingSupported;
    return Scaffold(
      appBar: AppBar(title: const Text('Slot Availability')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 4),
          Text(s.address, style: const TextStyle(color: AppTheme.mutedText)),
          const SizedBox(height: 8),
          KeyValueRow(label: 'Vehicle', value: v?.displayName ?? 'No vehicle selected'),
        ])),
        const SizedBox(height: 12),
        if (!supported)
          SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [Icon(Icons.info_outline, color: AppTheme.primaryNavy), SizedBox(width: 8), Expanded(child: Text('Online booking is not supported by this station.', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)))]),
            const SizedBox(height: 8),
            const Text('You can still view station details and get directions.', style: TextStyle(color: AppTheme.mutedText)),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Station Details')),
          ]))
        else ...[
          SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Date: ${_date.year}-${_date.month.toString().padLeft(2,'0')}-${_date.day.toString().padLeft(2,'0')}', style: const TextStyle(fontWeight: FontWeight.w700))),
              OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.date_range), label: const Text('Pick Date')),
            ]),
            const SizedBox(height: 6),
            const Text('Showing demonstration slots (not real-time availability).', style: TextStyle(fontSize: 12, color: AppTheme.mutedText)),
          ])),
          const SizedBox(height: 12),
          Row(children: [const Text('Time Slots', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)), const Spacer(), TextButton.icon(onPressed: _loading ? null : _refresh, icon: const Icon(Icons.refresh), label: const Text('Refresh'))]),
          const SizedBox(height: 6),
          if (_loading) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
          else ..._slots.map((slot) {
            final status = slot['status']!;
            final time = slot['time']!;
            final available = status == 'Available';
            final selected = _selectedSlot == time;
            final color = status == 'Available' ? const Color(0xFF2E9E6B) : (status == 'Booked' ? const Color(0xFFF0A23A) : const Color(0xFFD9534F));
            return Padding(padding: const EdgeInsets.only(bottom: 8), child: InkWell(
              onTap: available ? () => setState(() => _selectedSlot = time) : null,
              borderRadius: BorderRadius.circular(14),
              child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: selected ? const Color(0xFFEAF6FD) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: selected ? AppTheme.buttonBlue : AppTheme.borderGrey, width: selected ? 1.5 : 1)),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(time, style: TextStyle(fontWeight: FontWeight.w700, color: available ? AppTheme.darkText : AppTheme.mutedText)), const SizedBox(height: 2), Text(available ? 'Tap to select' : 'Not selectable', style: const TextStyle(fontSize: 12, color: AppTheme.mutedText))])),
                  StatusChip(label: status, color: color),
                ])),
            ));
          }),
          const SizedBox(height: 10),
          SizedBox(height: 50, child: FilledButton(onPressed: _selectedSlot == null ? null : () { if (v == null) { showAppSnack(context, 'Please add a vehicle profile before booking.', error: true); return; } Navigator.push(context, MaterialPageRoute<void>(builder: (_) => BookingConfirmationScreen(stationId: s.id, date: _date, timeSlot: _selectedSlot!))); }, child: const Text('Continue to Booking'))),
          const SizedBox(height: 8),
          if (_selectedSlot == null) const Text('Select an available slot to continue.', style: TextStyle(color: AppTheme.mutedText, fontSize: 12)),
        ],
      ]),
    );
  }
}
