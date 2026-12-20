import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';

class ReviewReportsScreen extends StatefulWidget {
  const ReviewReportsScreen({super.key});
  @override
  State<ReviewReportsScreen> createState() => _ReviewReportsScreenState();
}

class _ReviewReportsScreenState extends State<ReviewReportsScreen> {
  String _filter = 'All';
  @override
  Widget build(BuildContext context) {
    final items = AppStore.instance.reports.where((r) => _filter == 'All' || r.status == _filter).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('User Reports')),
      backgroundColor: AppTheme.skyLight,
      body: Column(children: [
        SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: Row(children: [for (final s in ['All','Pending Review','Reviewed','Verified','Needs More Info','Rejected']) Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(s), selected: _filter == s, onSelected: (_) => setState(() => _filter = s)))])),
        Expanded(child: items.isEmpty ? const MessageState(icon: Icons.inbox_outlined, title: 'No reports', message: 'No user reports match this filter.') : ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, index) => const SizedBox(height: 10), itemBuilder: (context, i) {
          final r = items[i];
          return SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(r.stationName, style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.darkText))), StatusChip(label: r.status, color: statusColor(r.status))]),
            const SizedBox(height: 4),
            Text('${r.category} • ${r.id}', style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
            Text('Submitted: ${r.submittedAt}', style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: () async { await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ReportDetailsScreen(reportId: r.id))); setState(() {}); }, child: const Text('View Details')),
          ]));
        })),
      ]),
    );
  }
}

class ReportDetailsScreen extends StatefulWidget {
  const ReportDetailsScreen({super.key, required this.reportId});
  final String reportId;
  @override
  State<ReportDetailsScreen> createState() => _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  final _note = TextEditingController();
  @override
  void dispose() { _note.dispose(); super.dispose(); }

  void _setStatus(String status) {
    final r = AppStore.instance.reports.firstWhere((e) => e.id == widget.reportId);
    setState(() { r.status = status; });
    showAppSnack(context, 'Report marked as "$status".');
    // add notification demo
    AppStore.instance.addNotification(AppNotification(id: 'n${DateTime.now().millisecondsSinceEpoch}', title: 'Station Report Update', message: 'Your report ${r.id} for ${r.stationName} was marked as $status (demo).', dateTime: DateTime.now().toString().substring(0,16), category: 'Station Report Updates'));
  }

  @override
  Widget build(BuildContext context) {
    final r = AppStore.instance.reports.firstWhere((e) => e.id == widget.reportId);
    return Scaffold(
      appBar: AppBar(title: const Text('Report Details')),
      backgroundColor: AppTheme.skyLight,
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(r.stationName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkText))), StatusChip(label: r.status, color: statusColor(r.status))]),
          const SizedBox(height: 6),
          Text(r.stationAddress, style: const TextStyle(color: AppTheme.mutedText)),
          const Divider(height: 20),
          KeyValueRow(label: 'Report ID', value: r.id),
          KeyValueRow(label: 'Category', value: r.category),
          KeyValueRow(label: 'Submitted', value: r.submittedAt),
          const SizedBox(height: 8),
          const Text('Description', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.darkText)),
          const SizedBox(height: 4),
          Text(r.description, style: const TextStyle(color: AppTheme.darkText)),
          const SizedBox(height: 10),
          const Text('Attachment: None (not supported in demo)', style: TextStyle(color: AppTheme.mutedText, fontSize: 12)),
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Admin Action', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          const Text('Administrative verification is required. Do not automatically change official station info from a user report.', style: TextStyle(color: AppTheme.mutedText, fontSize: 12)),
          const SizedBox(height: 10),
          TextField(controller: _note, decoration: const InputDecoration(labelText: 'Admin note / reason (optional)')),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton(onPressed: () => _setStatus('Reviewed'), child: const Text('Mark as Reviewed')),
            FilledButton(onPressed: () => _setStatus('Verified'), style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2E9E6B)), child: const Text('Mark as Verified')),
            OutlinedButton(onPressed: () => _setStatus('Needs More Info'), child: const Text('Needs More Info')),
            OutlinedButton(onPressed: () => _setStatus('Rejected'), style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFD9534F)), child: const Text('Reject Report')),
          ]),
        ])),
      ]),
    );
  }
}
