import 'package:material_ui/material_ui.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_helpers.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = AppStore.instance.profile;
    _name = TextEditingController(text: p.name);
    _email = TextEditingController(text: p.email);
    _phone = TextEditingController(text: p.phone);
  }

  @override
  void dispose() { _name.dispose(); _email.dispose(); _phone.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final p = AppStore.instance.profile;
    p.name = _name.text.trim();
    p.email = _email.text.trim();
    p.phone = _phone.text.trim();
    if (!mounted) return;
    setState(() => _saving = false);
    showAppSnack(context, 'Profile updated (demo).');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppStore.instance.profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      backgroundColor: AppTheme.skyLight,
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Column(children: [
            CircleAvatar(radius: 42, backgroundColor: const Color(0xFFD9EFFB), child: Text(p.computedInitials, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppTheme.buttonBlue))),
            const SizedBox(height: 8),
            TextButton.icon(onPressed: () { showAppSnack(context, 'Photo upload not connected in this demo.'); }, icon: const Icon(Icons.camera_alt_outlined), label: const Text('Change photo (placeholder)')),
          ])),
          const SizedBox(height: 12),
          SectionCard(child: Column(children: [
            TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)), validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null),
            const SizedBox(height: 14),
            TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined)), validator: (v) { final s = v?.trim() ?? ''; if (s.isEmpty) return 'Email is required'; if (!s.contains('@') || !s.contains('.')) return 'Enter a valid email'; return null; }),
            const SizedBox(height: 14),
            TextFormField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined)), validator: (v) { final s = v?.trim() ?? ''; if (s.isEmpty) return 'Phone number is required'; if (s.length < 7) return 'Enter a valid phone number'; return null; }),
          ])),
          const SizedBox(height: 20),
          SizedBox(height: 50, child: FilledButton(onPressed: _saving ? null : _save, child: _saving ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Save Changes'))),
          const SizedBox(height: 10),
          SizedBox(height: 50, child: OutlinedButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel'))),
        ])),
      )),
    );
  }
}
