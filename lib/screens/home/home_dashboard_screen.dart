import 'package:material_ui/material_ui.dart';

import '../../models/station.dart';
import '../auth/login_screen.dart';
import '../garage/garage_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key, this.userName = 'Rider'});

  final String userName;

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _navIndex = 0;

  static const _stations = <Station>[
    Station(name: 'Liberty EV Hub', distanceKm: 1.2, availability: 'Available', powerKw: 7),
    Station(name: 'Gulberg Green Charge', distanceKm: 2.8, availability: 'Busy', powerKw: 11),
    Station(name: 'Johar Town E-Point', distanceKm: 4.5, availability: 'Available', powerKw: 22),
  ];

  void _comingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature screen will be implemented later.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _DashboardBody(
        userName: widget.userName,
        stations: _stations,
        onFindStation: () => _comingSoon('Map / station search'),
        onQuickAccess: _handleQuickAccess,
        onStationDetails: _showStationDetails,
        onNotification: () => _comingSoon('Notifications'),
        onProfile: _showProfileSheet,
      ),
      const _PlaceholderPage(
        icon: Icons.map_outlined,
        title: 'Map',
        message: 'Map view will be implemented in a later step.',
      ),
      const _PlaceholderPage(
        icon: Icons.calendar_month_outlined,
        title: 'Bookings',
        message: 'Bookings will be implemented in a later step.',
      ),
      _ProfilePlaceholder(onLogout: _logout, userName: widget.userName),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF3F9FD),
      body: SafeArea(child: pages[_navIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFD9EFFB),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Map'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Bookings'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  void _handleQuickAccess(String feature) {
    if (feature == 'My Vehicle') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const GarageScreen()),
      );
      return;
    }
    _comingSoon(feature);
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showProfileSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(radius: 28, backgroundColor: Color(0xFFD9EFFB), child: Icon(Icons.person, color: Color(0xFF0288D1))),
            const SizedBox(height: 12),
            Text(widget.userName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const Text('Lahore, Pakistan', style: TextStyle(color: Color(0xFF6A8798))),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.logout, color: Color(0xFF0288D1)),
              title: const Text('Log out'),
              onTap: () {
                Navigator.pop(context);
                _logout();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showStationDetails(Station station) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(station.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0D47A1))),
            const SizedBox(height: 8),
            Text('Distance: ${station.distanceKm.toStringAsFixed(1)} km'),
            Text('Status: ${station.availability}'),
            Text('Charging power: ${station.powerKw} kW'),
            const SizedBox(height: 8),
            const Text('Sample station data for UI demonstration.', style: TextStyle(fontSize: 12, color: Color(0xFF6A8798))),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0288D1)),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.userName,
    required this.stations,
    required this.onFindStation,
    required this.onQuickAccess,
    required this.onStationDetails,
    required this.onNotification,
    required this.onProfile,
  });

  final String userName;
  final List<Station> stations;
  final VoidCallback onFindStation;
  final void Function(String) onQuickAccess;
  final void Function(Station) onStationDetails;
  final VoidCallback onNotification;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hello, $userName 👋', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF0D47A1))),
                  const SizedBox(height: 2),
                  const Text('Ready for a smart ride in Lahore?', style: TextStyle(color: Color(0xFF5C7F95))),
                ],
              ),
            ),
            IconButton(onPressed: onNotification, icon: const Icon(Icons.notifications_none_rounded), color: const Color(0xFF0D47A1), tooltip: 'Notifications'),
            InkWell(
              onTap: onProfile,
              borderRadius: BorderRadius.circular(20),
              child: const CircleAvatar(radius: 20, backgroundColor: Color(0xFFD9EFFB), child: Icon(Icons.person, color: Color(0xFF0288D1))),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const _BatteryCard(),
        const SizedBox(height: 16),
        SizedBox(
          height: 54,
          child: FilledButton.icon(
            onPressed: onFindStation,
            icon: const Icon(Icons.location_searching),
            label: const Text('Find Charging Station', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0288D1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          ),
        ),
        const SizedBox(height: 24),
        _sectionHeader('Nearby Charging Stations', 'Sample data'),
        const SizedBox(height: 10),
        ...stations.map((s) => Padding(padding: const EdgeInsets.only(bottom: 12), child: _StationCard(station: s, onView: () => onStationDetails(s)))),
        const SizedBox(height: 8),
        _sectionHeader('Quick Access', ''),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _QuickAccessCard(icon: Icons.two_wheeler, label: 'My Vehicle', onTap: () => onQuickAccess('My Vehicle'))),
            const SizedBox(width: 12),
            Expanded(child: _QuickAccessCard(icon: Icons.history, label: 'Trip History', onTap: () => onQuickAccess('Trip History'))),
            const SizedBox(width: 12),
            Expanded(child: _QuickAccessCard(icon: Icons.ev_station, label: 'Charging Stations', onTap: () => onQuickAccess('Charging Stations'))),
          ],
        ),
      ],
    );
  }

  Widget _sectionHeader(String title, String trailing) {
    return Row(
      children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF163B5A)))),
        if (trailing.isNotEmpty) Text(trailing, style: const TextStyle(fontSize: 12, color: Color(0xFF7A97A8))),
      ],
    );
  }
}

class _BatteryCard extends StatelessWidget {
  const _BatteryCard();

  @override
  Widget build(BuildContext context) {
    const percent = 78;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF039BE5), Color(0xFF4FC3F7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Color(0x33039BE5), blurRadius: 18, offset: Offset(0, 10))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('My E-Bike', style: TextStyle(color: Colors.white70, fontSize: 14)),
                SizedBox(height: 4),
                Text('Jolta JE-70D (sample)', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                SizedBox(height: 16),
                Text('78%', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800)),
                SizedBox(height: 4),
                Text('Estimated range: 62 km', style: TextStyle(color: Colors.white, fontSize: 14)),
                SizedBox(height: 10),
                Text('Sample vehicle data', style: TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: const [
                SizedBox(
                  width: 96,
                  height: 96,
                  child: CircularProgressIndicator(value: percent / 100, strokeWidth: 9, backgroundColor: Color(0x55FFFFFF), valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                ),
                Icon(Icons.bolt, color: Colors.white, size: 34),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StationCard extends StatelessWidget {
  const _StationCard({required this.station, required this.onView});
  final Station station;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final available = station.availability == 'Available';
    final statusColor = available ? const Color(0xFF2EAD66) : const Color(0xFFF0A23A);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFDCEFF9))),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: const Color(0xFFEAF6FD), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.ev_station, color: Color(0xFF0288D1)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(station.name, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF163B5A))),
                const SizedBox(height: 4),
                Text('${station.distanceKm.toStringAsFixed(1)} km • ${station.powerKw} kW', style: const TextStyle(fontSize: 12, color: Color(0xFF6A8798))),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                  child: Text(station.availability, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor)),
                ),
              ],
            ),
          ),
          TextButton(onPressed: onView, child: const Text('View Details')),
        ],
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFDCEFF9))),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF0288D1), size: 28),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF163B5A))),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: const Color(0xFF7FB6D5)),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF0D47A1))),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF5C7F95))),
          ],
        ),
      ),
    );
  }
}

class _ProfilePlaceholder extends StatelessWidget {
  const _ProfilePlaceholder({required this.onLogout, required this.userName});
  final VoidCallback onLogout;
  final String userName;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(radius: 38, backgroundColor: Color(0xFFD9EFFB), child: Icon(Icons.person, size: 40, color: Color(0xFF0288D1))),
            const SizedBox(height: 12),
            Text(userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0D47A1))),
            const SizedBox(height: 4),
            const Text('Lahore, Pakistan', style: TextStyle(color: Color(0xFF6A8798))),
            const SizedBox(height: 20),
            OutlinedButton.icon(onPressed: onLogout, icon: const Icon(Icons.logout), label: const Text('Log out')),
          ],
        ),
      ),
    );
  }
}
