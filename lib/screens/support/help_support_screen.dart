import 'package:material_ui/material_ui.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Frequently Asked Questions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
        const SizedBox(height: 10),
        _faq('How do I find charging stations?', 'Open the Stations tab to see nearby charging stations in a list. You can search by name or location, use filters, or switch to map view. Tap a station to see full details.'),
        _faq('How do I check vehicle compatibility?', 'Open a station\'s details and tap "Check Compatibility". The app compares your saved vehicle connector/charging requirement with the station\'s connector info. If information is missing, the result will be "Not Verified".'),
        _faq('How does battery range estimation work?', 'Go to Range Estimator from Home or Profile. The estimate uses your battery percentage and either your energy consumption (Wh/km) or your max range. It is a simple calculation (demo) - not a real-time battery reading or trained AI prediction. Actual range varies with speed, load, road, and battery condition.'),
        _faq('How do booking and check-in work?', 'If a station supports online booking, choose a date and an available slot, then confirm. After confirmation you\'ll see booking details. Arrive within 15 minutes of the start time and use Check In. In this demo, booking and check-in are simulated and not connected to a real station system.'),
        _faq('What happens if I don\'t check in?', 'Confirmed bookings have a 15-minute arrival grace period. If you don\'t check in, the booking may be released only after confirmation from the booking service. This demo shows the policy/status but does not run a real automatic timer.'),
        _faq('How do I report station information?', 'Open a station\'s details and tap "Report Station Status". Choose a category, describe the issue, and submit. Reports are reviewed by an administrator and do not automatically change official station data.'),
        _faq('Why does a station show "Live availability not provided"?', 'Live connector availability requires a real-time data source. This app does not assume availability. "Operational" status means the station is reported as operational, not that a connector is currently free.'),
        const SizedBox(height: 16),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('Contact Support', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          SizedBox(height: 8),
          Text('For demo/support inquiries:', style: TextStyle(color: AppTheme.mutedText)),
          SizedBox(height: 6),
          Text('Email: support@erideassist.demo', style: TextStyle(color: AppTheme.darkText)),
          Text('Phone: +92 42 0000 0000 (demo)', style: TextStyle(color: AppTheme.darkText)),
          SizedBox(height: 6),
          Text('Support contact details are placeholders for the FYP demo.', style: TextStyle(fontSize: 12, color: AppTheme.mutedText)),
        ])),
      ]),
    );
  }

  Widget _faq(String q, String a) {
    return Padding(padding: const EdgeInsets.only(bottom: 8), child: SectionCard(padding: EdgeInsets.zero, child: ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      title: Text(q, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText, fontSize: 14)),
      children: [Text(a, style: const TextStyle(color: AppTheme.mutedText, height: 1.4))],
    )));
  }
}
