import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';

class ReportStationScreen extends StatefulWidget {
  const ReportStationScreen({super.key, required this.stationId});
  final String stationId;
  @override
  State<ReportStationScreen> createState() => _ReportStationScreenState();
}

class _ReportStationScreenState extends State<ReportStationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _desc = TextEditingController();
  String _category = 'Incorrect Station Information';
  bool _submitting = false;
  bool _submitted = false;

  @override
  void dispose() { _desc.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final s = AppStore.instance.stations.firstWhere((e) => e.id == widget.stationId);
    AppStore.instance.addReport(StationReport(id: 'R-${DateTime.now().millisecondsSinceEpoch % 100000}', stationName: s.name, stationAddress: s.address, category: _category, description: _desc.text.trim(), submittedAt: DateTime.now().toString().substring(0, 16)));
    if (!mounted) return;
    setState(() { _submitting = false; _submitted = true; });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance.stations.firstWhere((e) => e.id == widget.stationId);
    return Scaffold(
      appBar: AppBar(title: const Text('Report Station Status')),
      backgroundColor: AppTheme.skyLight,
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: _submitted ? _success(context) : Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Station', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 6),
          Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(s.address, style: const TextStyle(color: AppTheme.mutedText)),
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(children: [
          DropdownButtonFormField<String>(initialValue: _category, decoration: const InputDecoration(labelText: 'Report Category'), items: const [
            DropdownMenuItem(value: 'Station Closed', child: Text('Station Closed')),
            DropdownMenuItem(value: 'Station Not Working', child: Text('Station Not Working')),
            DropdownMenuItem(value: 'Connector Damaged', child: Text('Connector Damaged')),
            DropdownMenuItem(value: 'Incorrect Station Information', child: Text('Incorrect Station Information')),
            DropdownMenuItem(value: 'Station Occupied', child: Text('Station Occupied')),
            DropdownMenuItem(value: 'Other', child: Text('Other')),
          ], onChanged: (v) => setState(() => _category = v ?? _category)),
          const SizedBox(height: 14),
          TextFormField(controller: _desc, maxLines: 4, decoration: const InputDecoration(labelText: 'Description', alignLabelWithHint: true, hintText: 'Describe the issue...'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Description is required' : null),
          const SizedBox(height: 14),
          OutlinedButton.icon(onPressed: () { showAppSnack(context, 'Photo attachment not connected in this demo.'); }, icon: const Icon(Icons.attach_file), label: const Text('Attach photo (optional, not connected)')),
        ])),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFEAF6FD), borderRadius: BorderRadius.circular(12)), child: const Text('Your report will be reviewed by an administrator. Submitting a report does not automatically change official station availability.', style: TextStyle(color: AppTheme.darkText, fontSize: 12))),
        const SizedBox(height: 18),
        SizedBox(height: 50, child: FilledButton(onPressed: _submitting ? null : _submit, child: _submitting ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Submit Report'))),
        const SizedBox(height: 10),
        SizedBox(height: 50, child: OutlinedButton(onPressed: _submitting ? null : () => Navigator.pop(context), child: const Text('Cancel'))),
      ])))),
    );
  }

  Widget _success(BuildContext context) {
    return Column(children: [
      const SizedBox(height: 40),
      const Icon(Icons.check_circle, color: Color(0xFF2E9E6B), size: 72),
      const SizedBox(height: 14),
      const Text('Report submitted', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
      const SizedBox(height: 8),
      const Text('Thank you. Your report was saved as demo data and will be reviewed by an administrator.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.mutedText)),
      const SizedBox(height: 24),
      SizedBox(width: double.infinity, height: 50, child: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Station'))),
    ]);
  }
}
