import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import '../vehicle/vehicle_profile_screen.dart';
import '../history/history_screen.dart';
import '../notifications/notifications_screen.dart';
import '../settings/settings_screen.dart';
import '../support/help_support_screen.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onChanged});
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final p = store.profile;
    final v = store.vehicle;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Text('Profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
        const SizedBox(height: 16),
        SectionCard(child: Row(children: [
          CircleAvatar(radius: 34, backgroundColor: const Color(0xFFD9EFFB), child: Text(p.computedInitials, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.buttonBlue))),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
            const SizedBox(height: 2),
            Text(p.email, style: const TextStyle(color: AppTheme.mutedText)),
            if (p.phone.isNotEmpty) Text(p.phone, style: const TextStyle(color: AppTheme.mutedText)),
          ])),
        ])),
        const SizedBox(height: 12),
        SizedBox(height: 48, child: OutlinedButton.icon(onPressed: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const EditProfileScreen())); onChanged(); }, icon: const Icon(Icons.edit_outlined), label: const Text('Edit Profile'))),
        const SizedBox(height: 16),
        const Text('Saved Vehicle', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
        const SizedBox(height: 8),
        SectionCard(child: v == null
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('No vehicle saved yet.', style: TextStyle(color: AppTheme.mutedText)),
                const SizedBox(height: 8),
                FilledButton(onPressed: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const VehicleProfileScreen())); onChanged(); }, child: const Text('Add Vehicle')),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [const Icon(Icons.two_wheeler, color: AppTheme.buttonBlue), const SizedBox(width: 8), Expanded(child: Text(v.displayName, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)))]),
                const SizedBox(height: 6),
                Text('${v.type} • ${v.currentBatteryPercent}% battery', style: const TextStyle(color: AppTheme.mutedText)),
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const VehicleProfileScreen())); onChanged(); }, child: const Text('Manage Vehicle'))),
              ])),
        const SizedBox(height: 16),
        _navTile(context, Icons.calendar_month_outlined, 'My Bookings', 'View and manage your bookings', () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const HistoryScreen(initialTab: 0))); }),
        _navTile(context, Icons.history, 'Booking & Trip History', 'See past bookings and trips', () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const HistoryScreen())); }),
        _navTile(context, Icons.notifications_outlined, 'Notifications', 'Booking updates and alerts', () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const NotificationsScreen())); onChanged(); }),
        _navTile(context, Icons.settings_outlined, 'Settings', 'App preferences and info', () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SettingsScreen())); onChanged(); }),
        _navTile(context, Icons.help_outline, 'Help & Support', 'FAQs and guidance', () { Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const HelpSupportScreen())); }),
        const SizedBox(height: 10),
        SizedBox(height: 50, child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFD9534F), side: const BorderSide(color: Color(0xFFD9534F))),
          onPressed: () async {
            final confirm = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
              title: const Text('Log out?'),
              content: const Text('You will be returned to the login screen. (Demo only)'),
              actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Log out'))],
            ));
            if (confirm == true && context.mounted) {
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => const LoginScreen()), (r) => false);
            }
          },
          icon: const Icon(Icons.logout), label: const Text('Logout'),
        )),
        const SizedBox(height: 8),
        const Center(child: Text('Demo profile. No real account backend.', style: TextStyle(fontSize: 12, color: AppTheme.mutedText))),
      ],
    );
  }

  Widget _navTile(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SectionCard(padding: EdgeInsets.zero, child: ListTile(
        leading: Icon(icon, color: AppTheme.buttonBlue),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkText)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.mutedText)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      )),
    );
  }
}
