import 'package:material_ui/material_ui.dart';

import '../../widgets/app_logo.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void _goToOnboarding(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEAF7FF), Color(0xFFBFE8FF), Color(0xFFEFFBFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              children: [
                const Spacer(),
                const AppLogo(size: 96),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: const [
                      _VehicleVisual(
                        icon: Icons.electric_bike,
                        label: 'E-Bike',
                      ),
                      SizedBox(
                        height: 56,
                        child: VerticalDivider(color: Color(0xFFB3DDF2)),
                      ),
                      _VehicleVisual(
                        icon: Icons.electric_scooter,
                        label: 'E-Scooter',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Your smart EV companion in Lahore, Pakistan.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF35607A),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () => _goToOnboarding(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0288D1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Get Started',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Lahore, Pakistan',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF5C7F95),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VehicleVisual extends StatelessWidget {
  const _VehicleVisual({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 58, color: const Color(0xFF0288D1)),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF0D47A1),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
