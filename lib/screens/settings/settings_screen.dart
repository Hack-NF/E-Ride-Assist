import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import '../profile/edit_profile_screen.dart';
import '../vehicle/vehicle_profile_screen.dart';
import '../support/help_support_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _bookingNotifs = true;
  bool _stationNotifs = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _section('Account'),
        _tile(Icons.person_outline, 'Account Settings / Edit Profile', 'Update your name, email, phone', () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const EditProfileScreen())); setState(() {}); }),
        _tile(Icons.two_wheeler, 'Vehicle Settings', 'Manage your saved vehicle', () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const VehicleProfileScreen())); setState(() {}); }),
        _section('Preferences'),
        SectionCard(padding: EdgeInsets.zero, child: Column(children: [
          SwitchListTile(title: const Text('Booking notifications'), subtitle: const Text('Confirmation, reminders, updates (demo toggle)'), value: _bookingNotifs, onChanged: (v) => setState(() => _bookingNotifs = v)),
          const Divider(height: 0),
          SwitchListTile(title: const Text('Station/report notifications'), subtitle: const Text('Station report updates (demo toggle)'), value: _stationNotifs, onChanged: (v) => setState(() => _stationNotifs = v)),
        ])),
        const SizedBox(height: 8),
        _tile(Icons.location_on_outlined, 'Location Permission Information', 'How location is used', () => _infoDialog(context, 'Location Permission', 'E-Ride Assist uses your location to show nearby charging stations and estimate distance. Location permission and GPS verification are not fully connected in this demo. You can manage location permissions from your Android device settings.')),
        _section('About & Support'),
        _tile(Icons.privacy_tip_outlined, 'Privacy Policy', 'How your data is handled', () => _infoDialog(context, 'Privacy Policy (Demo)', 'This is a demonstration app. No real personal data is transmitted to a backend. In a production version, this screen would describe what data is collected, how it is used, and your rights.')),
        _tile(Icons.description_outlined, 'Terms and Conditions', 'Usage terms', () => _infoDialog(context, 'Terms and Conditions (Demo)', 'By using E-Ride Assist (demo), you acknowledge that station data, availability, and booking flows shown here may be simulated. Always verify station details on-site.')),
        _tile(Icons.help_outline, 'Help & Support', 'FAQs and guidance', () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const HelpSupportScreen())); }),
        _tile(Icons.info_outline, 'About E-Ride Assist', 'App information', () => _infoDialog(context, 'About E-Ride Assist', 'E-Ride Assist\nVersion 1.0.0 (demo)\n\nA mobile application for electric bike and scooter users in Lahore, Pakistan. Helps find charging stations, estimate range, check compatibility, and manage booking workflows (demo).')),
        _section('Administration (Demo)'),
        _tile(Icons.admin_panel_settings_outlined, 'Administrator Dashboard', 'Manage stations and reports (demo)', () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const AdminDashboardScreen())); }),
        const SizedBox(height: 16),
        SizedBox(height: 50, child: OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFD9534F), side: const BorderSide(color: Color(0xFFD9534F))), onPressed: () async { final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Log out?'), content: const Text('Return to login screen? (Demo)'), actions: [TextButton(onPressed: ()=>Navigator.pop(c,false), child: const Text('Cancel')), FilledButton(onPressed: ()=>Navigator.pop(c,true), child: const Text('Log out'))])); if (ok == true && context.mounted) { Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => const LoginScreen()), (r) => false); } }, icon: const Icon(Icons.logout), label: const Text('Logout'))),
      ]),
    );
  }

  Widget _section(String title) => Padding(padding: const EdgeInsets.fromLTRB(4, 12, 4, 8), child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.mutedText)));
  Widget _tile(IconData icon, String title, String subtitle, VoidCallback onTap) => Padding(padding: const EdgeInsets.only(bottom: 8), child: SectionCard(padding: EdgeInsets.zero, child: ListTile(leading: Icon(icon, color: AppTheme.buttonBlue), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkText)), subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)), trailing: const Icon(Icons.chevron_right), onTap: onTap)));
  void _infoDialog(BuildContext context, String title, String body) { showDialog<void>(context: context, builder: (c) => AlertDialog(title: Text(title), content: SingleChildScrollView(child: Text(body)), actions: [FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Close'))])); }
}
