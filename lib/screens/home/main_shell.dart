import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../stations/stations_screen.dart';
import '../history/history_screen.dart';
import '../profile/profile_screen.dart';
import '../notifications/notifications_screen.dart';
import '../stations/station_details_screen.dart';
import '../vehicle/vehicle_profile_screen.dart';
import '../booking/range_estimator_screen.dart';
import '../booking/booking_details_screen.dart';
import '../settings/settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.userName = 'Rider', this.initialIndex = 0});
  final String userName;
  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index;
  late String _name;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _name = widget.userName;
    if (AppStore.instance.profile.name == 'Rider' && widget.userName != 'Rider') {
      AppStore.instance.profile.name = widget.userName;
    } else {
      _name = AppStore.instance.profile.name;
    }
  }

  void _goTab(int i) => setState(() => _index = i);
  void _refresh() => setState(() { _name = AppStore.instance.profile.name; });

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _HomeTab(
        userName: _name,
        onOpenStations: () => _goTab(1),
        onOpenBookings: () => _goTab(2),
        onOpenHistory: () => _goTab(3),
        onOpenProfile: () => _goTab(4),
        onOpenNotifications: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const NotificationsScreen())); _refresh(); },
        onOpenSettings: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SettingsScreen())); _refresh(); },
        onRefresh: _refresh,
      ),
      const StationsScreen(),
      BookingsTab(onChanged: _refresh),
      const HistoryScreen(),
      ProfileScreen(onChanged: _refresh),
    ];

    return Scaffold(
      backgroundColor: AppTheme.skyLight,
      body: SafeArea(child: IndexedStack(index: _index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTab,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFD9EFFB),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.ev_station_outlined), selectedIcon: Icon(Icons.ev_station), label: 'Stations'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Bookings'),
          NavigationDestination(icon: Icon(Icons.history), selectedIcon: Icon(Icons.history), label: 'History'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.userName, required this.onOpenStations, required this.onOpenBookings, required this.onOpenHistory, required this.onOpenProfile, required this.onOpenNotifications, required this.onOpenSettings, required this.onRefresh});
  final String userName;
  final VoidCallback onOpenStations;
  final VoidCallback onOpenBookings;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenSettings;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final vehicle = store.vehicle;
    final nearby = store.stations.take(3).toList();
    final unread = store.notifications.where((n) => !n.read).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Hello, $userName', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
            const SizedBox(height: 2),
            const Text('Ready for a smart ride in Lahore?', style: TextStyle(color: AppTheme.mutedText)),
          ])),
          Stack(children: [
            IconButton(onPressed: onOpenNotifications, icon: const Icon(Icons.notifications_none_rounded), color: AppTheme.primaryNavy, tooltip: 'Notifications'),
            if (unread > 0) Positioned(right: 8, top: 8, child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFFD9534F), shape: BoxShape.circle))),
          ]),
          InkWell(onTap: onOpenProfile, borderRadius: BorderRadius.circular(20), child: CircleAvatar(radius: 20, backgroundColor: const Color(0xFFD9EFFB), child: Text(store.profile.computedInitials, style: const TextStyle(color: AppTheme.buttonBlue, fontWeight: FontWeight.w700)))),
        ]),
        const SizedBox(height: 20),
        _VehicleCard(vehicle: vehicle, onManage: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const VehicleProfileScreen())); onRefresh(); }, onEstimate: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const RangeEstimatorScreen())); onRefresh(); }),
        const SizedBox(height: 16),
        SizedBox(height: 54, child: FilledButton.icon(onPressed: onOpenStations, icon: const Icon(Icons.location_searching), label: const Text('Find Charging Station', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)), style: FilledButton.styleFrom(backgroundColor: AppTheme.buttonBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))))),
        const SizedBox(height: 24),
        _sectionHeader('Nearby Charging Stations', 'Sample data'),
        const SizedBox(height: 10),
        ...nearby.map((s) => Padding(padding: const EdgeInsets.only(bottom: 12), child: _StationTile(station: s, onView: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => StationDetailsScreen(stationId: s.id))); onRefresh(); }))),
        Align(alignment: Alignment.centerLeft, child: TextButton.icon(onPressed: onOpenStations, icon: const Icon(Icons.arrow_forward), label: const Text('View all stations'))),
        const SizedBox(height: 8),
        _sectionHeader('Quick Access', ''),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _Quick(icon: Icons.two_wheeler, label: 'My Vehicle', onTap: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const VehicleProfileScreen())); onRefresh(); })),
          const SizedBox(width: 12),
          Expanded(child: _Quick(icon: Icons.history, label: 'Trip History', onTap: onOpenHistory)),
          const SizedBox(width: 12),
          Expanded(child: _Quick(icon: Icons.ev_station, label: 'Charging Stations', onTap: onOpenStations)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _Quick(icon: Icons.calendar_month, label: 'My Bookings', onTap: onOpenBookings)),
          const SizedBox(width: 12),
          Expanded(child: _Quick(icon: Icons.speed, label: 'Range Estimator', onTap: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const RangeEstimatorScreen())); onRefresh(); })),
          const SizedBox(width: 12),
          Expanded(child: _Quick(icon: Icons.settings_outlined, label: 'Settings', onTap: onOpenSettings)),
        ]),
      ],
    );
  }

  Widget _sectionHeader(String title, String trailing) {
    return Row(children: [
      Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.darkText))),
      if (trailing.isNotEmpty) Text(trailing, style: const TextStyle(fontSize: 12, color: AppTheme.mutedText)),
    ]);
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle, required this.onManage, required this.onEstimate});
  final dynamic vehicle;
  final VoidCallback onManage;
  final VoidCallback onEstimate;
  @override
  Widget build(BuildContext context) {
    if (vehicle == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppTheme.borderGrey)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('No vehicle saved', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 6),
          const Text('Add your vehicle to get range estimates and compatibility checks.', style: TextStyle(color: AppTheme.mutedText)),
          const SizedBox(height: 12),
          FilledButton(onPressed: onManage, child: const Text('Add Vehicle')),
        ]),
      );
    }
    final percent = (vehicle.currentBatteryPercent as int).clamp(0, 100);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF039BE5), Color(0xFF4FC3F7)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(24), boxShadow: const [BoxShadow(color: Color(0x33039BE5), blurRadius: 18, offset: Offset(0, 10))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(vehicle.type as String, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 4),
            Text(vehicle.displayName as String, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            Text('$percent%', style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(vehicle.maxRangeKm != null ? 'Max range (spec): ${vehicle.maxRangeKm} km' : 'Max range: not set', style: const TextStyle(color: Colors.white, fontSize: 13)),
            const SizedBox(height: 4),
            const Text('Sample vehicle data', style: TextStyle(color: Colors.white70, fontSize: 11)),
          ])),
          SizedBox(width: 90, height: 90, child: Stack(alignment: Alignment.center, children: [
            SizedBox(width: 90, height: 90, child: CircularProgressIndicator(value: percent / 100, strokeWidth: 8, backgroundColor: const Color(0x55FFFFFF), valueColor: const AlwaysStoppedAnimation<Color>(Colors.white))),
            const Icon(Icons.bolt, color: Colors.white, size: 30),
          ])),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          OutlinedButton(onPressed: onManage, style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white70)), child: const Text('Manage')),
          const SizedBox(width: 10),
          TextButton(onPressed: onEstimate, style: TextButton.styleFrom(foregroundColor: Colors.white), child: const Text('Estimate range')),
        ])
      ]),
    );
  }
}

class _StationTile extends StatelessWidget {
  const _StationTile({required this.station, required this.onView});
  final dynamic station;
  final VoidCallback onView;
  @override
  Widget build(BuildContext context) {
    final status = station.operationalStatus as String;
    final color = status == 'Operational' ? const Color(0xFF2E9E6B) : (status == 'Planned' ? const Color(0xFFF0A23A) : AppTheme.mutedText);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFDCEFF9))),
      child: Row(children: [
        Container(width: 46, height: 46, decoration: BoxDecoration(color: const Color(0xFFEAF6FD), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.ev_station, color: AppTheme.buttonBlue)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(station.name as String, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)),
          const SizedBox(height: 4),
          Text('${(station.distanceKm as double).toStringAsFixed(1)} km • ${station.address}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppTheme.mutedText)),
          const SizedBox(height: 6),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)), child: Text(status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color))),
        ])),
        TextButton(onPressed: onView, child: const Text('View')),
      ]),
    );
  }
}

class _Quick extends StatelessWidget {
  const _Quick({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18), child: Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFDCEFF9))),
      child: Column(children: [Icon(icon, color: AppTheme.buttonBlue, size: 26), const SizedBox(height: 8), Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.darkText))]),
    ));
  }
}

class BookingsTab extends StatelessWidget {
  const BookingsTab({super.key, required this.onChanged});
  final VoidCallback onChanged;
  @override
  Widget build(BuildContext context) => _BookingsList(onChanged: onChanged);
}

class _BookingsList extends StatefulWidget {
  const _BookingsList({required this.onChanged});
  final VoidCallback onChanged;
  @override
  State<_BookingsList> createState() => _BookingsListState();
}

class _BookingsListState extends State<_BookingsList> {
  @override
  Widget build(BuildContext context) {
    final bookings = AppStore.instance.bookings;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('My Bookings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
        const SizedBox(height: 4),
        const Text('View and manage your charging bookings (demo data).', style: TextStyle(color: AppTheme.mutedText)),
        const SizedBox(height: 14),
        Expanded(
          child: bookings.isEmpty
              ? const Center(child: Text('No bookings yet. Book a slot from a station that supports booking.', textAlign: TextAlign.center))
              : ListView.separated(
                  itemCount: bookings.length,
                  separatorBuilder: (_, index) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final b = bookings[i];
                    final color = b.status == 'Confirmed' ? const Color(0xFF2E9E6B) : b.status == 'Pending' ? const Color(0xFFF0A23A) : (b.status == 'Cancelled' || b.status == 'Rejected' ? const Color(0xFFD9534F) : AppTheme.primaryNavy);
                    return InkWell(
                      onTap: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => BookingDetailsScreen(bookingId: b.id))); setState(() {}); widget.onChanged(); },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.borderGrey)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [Expanded(child: Text(b.stationName, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText))), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)), child: Text(b.status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)))]),
                          const SizedBox(height: 4),
                          Text('${b.date} • ${b.timeSlot}', style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
                          const SizedBox(height: 2),
                          Text('Booking ID: ${b.id}', style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
                        ]),
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
