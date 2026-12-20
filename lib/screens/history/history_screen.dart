import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import '../booking/booking_details_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.initialTab = 0});
  final int initialTab;
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  String _bookingFilter = 'All';
  String _search = '';
  @override
  void initState() { super.initState(); _tab = TabController(length: 2, vsync: this, initialIndex: widget.initialTab); }
  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History'), bottom: TabBar(controller: _tab, tabs: const [Tab(text: 'Booking History'), Tab(text: 'Trip History')])),
      backgroundColor: AppTheme.skyLight,
      body: TabBarView(controller: _tab, children: [_bookings(context), _trips(context)]),
    );
  }

  Widget _bookings(BuildContext context) {
    final items = AppStore.instance.bookings.where((b) {
      final matchFilter = _bookingFilter == 'All' || b.status == _bookingFilter;
      final q = _search.toLowerCase();
      final matchQ = q.isEmpty || b.stationName.toLowerCase().contains(q) || b.id.toLowerCase().contains(q);
      return matchFilter && matchQ;
    }).toList();
    return Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search by station or booking ID'), onChanged: (v) => setState(() => _search = v)),
      const SizedBox(height: 8),
      SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [for (final s in ['All','Confirmed','Pending','Completed','Cancelled','Rejected']) Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(s), selected: _bookingFilter == s, onSelected: (_) => setState(() => _bookingFilter = s)))])),
      const SizedBox(height: 10),
      Expanded(child: items.isEmpty ? const MessageState(icon: Icons.history, title: 'No booking history', message: 'No bookings match your filters.') : ListView.separated(itemCount: items.length, separatorBuilder: (_, index) => const SizedBox(height: 10), itemBuilder: (context, i) {
        final b = items[i];
        return SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(b.stationName, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText))), StatusChip(label: b.status, color: statusColor(b.status))]),
          const SizedBox(height: 4),
          Text('ID: ${b.id} • ${b.date}', style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
          Text(b.timeSlot, style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerLeft, child: OutlinedButton(onPressed: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => BookingDetailsScreen(bookingId: b.id))); setState(() {}); }, child: const Text('View Details'))),
        ]));
      })),
    ]));
  }

  Widget _trips(BuildContext context) {
    final trips = AppStore.instance.trips;
    if (trips.isEmpty) return const MessageState(icon: Icons.route_outlined, title: 'No trip history', message: 'No trips recorded yet. Trip history will appear when real trip tracking is connected.');
    return ListView.separated(padding: const EdgeInsets.all(16), itemCount: trips.length, separatorBuilder: (_, index) => const SizedBox(height: 10), itemBuilder: (context, i) {
      final t = trips[i];
      return SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Icon(Icons.route, color: AppTheme.buttonBlue), const SizedBox(width: 8), Expanded(child: Text('${t.from} → ${t.to}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)))]),
        const SizedBox(height: 8),
        KeyValueRow(label: 'Date', value: t.date),
        KeyValueRow(label: 'Distance', value: '${t.distanceKm.toStringAsFixed(1)} km'),
        KeyValueRow(label: 'Station', value: t.stationName),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () { showModalBottomSheet<void>(context: context, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (c) => Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Trip Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 10),
          KeyValueRow(label: 'From', value: t.from), KeyValueRow(label: 'To', value: t.to), KeyValueRow(label: 'Date', value: t.date), KeyValueRow(label: 'Distance', value: '${t.distanceKm.toStringAsFixed(1)} km'), KeyValueRow(label: 'Station', value: t.stationName),
          const SizedBox(height: 8), const Text('Sample/demo trip record.', style: TextStyle(color: AppTheme.mutedText, fontSize: 12)),
        ]))); }, child: const Text('View Details')),
      ]));
    });
  }
}
