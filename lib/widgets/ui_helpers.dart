import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderGrey),
        boxShadow: const [BoxShadow(color: Color(0x0A0A4D8C), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: child,
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

Color statusColor(String status) {
  final s = status.toLowerCase();
  if (s.contains('confirm') || s.contains('available') || s.contains('operational') || s.contains('success') || s.contains('checked in') || s.contains('verified') || s.contains('completed') || s.contains('ready')) {
    return const Color(0xFF2E9E6B);
  }
  if (s.contains('pending') || s.contains('planned') || s.contains('warning') || s.contains('waiting') || s.contains('expir') || s.contains('busy') || s.contains('requested')) {
    return const Color(0xFFF0A23A);
  }
  if (s.contains('reject') || s.contains('fail') || s.contains('cancel') || s.contains('unavailable') || s.contains('not compatible') || s.contains('closed') || s.contains('error')) {
    return const Color(0xFFD9534F);
  }
  return AppTheme.primaryNavy;
}

class MessageState extends StatelessWidget {
  const MessageState({super.key, required this.icon, required this.title, required this.message, this.actionLabel, this.onAction});
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: const Color(0xFF7FB6D5)),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText), textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(message, style: const TextStyle(color: AppTheme.mutedText), textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ]
          ],
        ),
      ),
    );
  }
}

class KeyValueRow extends StatelessWidget {
  const KeyValueRow({super.key, required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: const TextStyle(color: AppTheme.mutedText, fontSize: 13))),
          Expanded(child: Text(value, style: const TextStyle(color: AppTheme.darkText, fontWeight: FontWeight.w600, fontSize: 13))),
        ],
      ),
    );
  }
}

void showAppSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: error ? const Color(0xFFD9534F) : AppTheme.primaryNavy));
}
