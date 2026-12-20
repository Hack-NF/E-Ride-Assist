import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';
import '../booking/booking_details_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final items = AppStore.instance.notifications.where((n) => _filter == 'All' || n.category == _filter).toList();
    final categories = ['All', 'Booking Confirmation', 'Booking Updates', 'Check-In Reminder', 'Booking Expiry Warning', 'Booking Cancellation', 'Station Report Updates', 'General Application Notifications'];
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications'), actions: [
        TextButton(onPressed: () { setState(() { for (final n in AppStore.instance.notifications) { n.read = true; } }); }, child: const Text('Mark all read'))
      ]),
      backgroundColor: AppTheme.skyLight,
      body: Column(children: [
        SizedBox(height: 52, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), children: [for (final c in categories) Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(c, style: const TextStyle(fontSize: 11)), selected: _filter == c, onSelected: (_) => setState(() => _filter = c)))])),
        Expanded(child: items.isEmpty
            ? const MessageState(icon: Icons.notifications_none, title: 'No notifications', message: 'You\'re all caught up. Notifications about bookings and station reports will appear here.')
            : ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, index) => const SizedBox(height: 10), itemBuilder: (context, i) {
                final n = items[i];
                return Dismissible(
                  key: ValueKey(n.id),
                  direction: DismissDirection.endToStart,
                  background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.delete_outline, color: Colors.red)),
                  onDismissed: (_) { setState(() => AppStore.instance.notifications.removeWhere((x) => x.id == n.id)); },
                  child: InkWell(
                    onTap: () {
                      setState(() => n.read = true);
                      // navigate to booking details if related
                      final match = RegExp(r'(BK-\d+)').firstMatch(n.message);
                      if (match != null) {
                        final id = match.group(1)!;
                        final exists = AppStore.instance.bookings.any((b) => b.id == id);
                        if (exists) Navigator.push(context, MaterialPageRoute<void>(builder: (_) => BookingDetailsScreen(bookingId: id)));
                      }
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: n.read ? Colors.white : const Color(0xFFF0F8FF), borderRadius: BorderRadius.circular(14), border: Border.all(color: n.read ? AppTheme.borderGrey : const Color(0xFFB9DAF3))),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFFEAF6FD), borderRadius: BorderRadius.circular(12)), child: Icon(_iconFor(n.category), color: AppTheme.buttonBlue)),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [Expanded(child: Text(n.title, style: TextStyle(fontWeight: n.read ? FontWeight.w600 : FontWeight.w800, color: AppTheme.darkText))), if (!n.read) Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppTheme.buttonBlue, shape: BoxShape.circle))]),
                          const SizedBox(height: 4),
                          Text(n.message, style: const TextStyle(color: AppTheme.mutedText, fontSize: 13)),
                          const SizedBox(height: 6),
                          Text('${n.category} • ${n.dateTime}', style: const TextStyle(color: AppTheme.mutedText, fontSize: 11)),
                        ])),
                        IconButton(onPressed: () => setState(() => n.read = !n.read), icon: Icon(n.read ? Icons.mark_email_unread_outlined : Icons.mark_email_read_outlined, size: 20), tooltip: n.read ? 'Mark as unread' : 'Mark as read'),
                      ])),
                  ),
                );
              })),
      ]),
    );
  }

  IconData _iconFor(String cat) {
    switch (cat) {
      case 'Booking Confirmation': return Icons.check_circle_outline;
      case 'Booking Updates': return Icons.update;
      case 'Check-In Reminder': return Icons.alarm;
      case 'Booking Expiry Warning': return Icons.timer_off_outlined;
      case 'Booking Cancellation': return Icons.cancel_outlined;
      case 'Station Report Updates': return Icons.report_outlined;
      default: return Icons.notifications_outlined;
    }
  }
}
