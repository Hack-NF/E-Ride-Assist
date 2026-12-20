import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import 'manage_stations_screen.dart';
import 'review_reports_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final totalStations = store.stations.length;
    final totalReports = store.reports.length;
    final pending = store.reports.where((r) => r.status.toLowerCase().contains('pending')).length;
    final reviewed = store.reports.where((r) => r.status.toLowerCase().contains('reviewed') || r.status.toLowerCase().contains('verified')).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Administrator', style: TextStyle(color: AppTheme.mutedText)),
        const SizedBox(height: 4),
        const Text('E-Ride Assist Admin', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
        const SizedBox(height: 6),
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFFFF8E7), borderRadius: BorderRadius.circular(10)), child: const Text('Demo dashboard. Statistics shown are from local sample data, not a live backend.', style: TextStyle(fontSize: 12, color: Color(0xFF7A5A00)))),
        const SizedBox(height: 16),
        GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.5, children: [
          _stat('Station Records', '$totalStations', Icons.ev_station, AppTheme.buttonBlue),
          _stat('Total Reports', '$totalReports', Icons.report_outlined, AppTheme.primaryNavy),
          _stat('Pending Reports', '$pending', Icons.pending_actions, const Color(0xFFF0A23A)),
          _stat('Reviewed Reports', '$reviewed', Icons.verified_outlined, const Color(0xFF2E9E6B)),
        ]),
        const SizedBox(height: 18),
        const Text('Quick Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _action(context, Icons.edit_location_alt_outlined, 'Manage Stations', () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ManageStationsScreen())))),
          const SizedBox(width: 12),
          Expanded(child: _action(context, Icons.rate_review_outlined, 'Review Reports', () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ReviewReportsScreen())))),
        ]),
        const SizedBox(height: 18),
        const Text('Recent Station Updates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
        const SizedBox(height: 8),
        ...store.stations.take(3).map((s) => Padding(padding: const EdgeInsets.only(bottom: 8), child: SectionCard(child: Row(children: [const Icon(Icons.ev_station, color: AppTheme.buttonBlue), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)), Text('Status: ${s.operationalStatus} • ${s.lastUpdated ?? "No update time"}', style: const TextStyle(fontSize: 12, color: AppTheme.mutedText))]))])))),
        const SizedBox(height: 10),
        const Text('Recent User Reports', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
        const SizedBox(height: 8),
        if (store.reports.isEmpty) const SectionCard(child: Text('No reports submitted yet.', style: TextStyle(color: AppTheme.mutedText)))
        else ...store.reports.take(3).map((r) => Padding(padding: const EdgeInsets.only(bottom: 8), child: SectionCard(child: Row(children: [const Icon(Icons.report_outlined, color: Color(0xFFF0A23A)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(r.stationName, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)), Text('${r.category} • ${r.status}', style: const TextStyle(fontSize: 12, color: AppTheme.mutedText))]))])))),
      ]),
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color) {
    return Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.borderGrey)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color), const Spacer(), Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)), Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.mutedText))]));
  }
  Widget _action(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.borderGrey)), child: Column(children: [Icon(icon, color: AppTheme.buttonBlue, size: 30), const SizedBox(height: 8), Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText))])));
  }
}
