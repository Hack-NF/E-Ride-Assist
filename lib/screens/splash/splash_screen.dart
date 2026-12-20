import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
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
        decoration: const BoxDecoration(gradient: AppTheme.screenSkyGradient),
        child: Stack(
          children: [
            const Positioned(top: -40, right: -30, child: _GlowCircle(size: 180, color: Color(0x332DA9F4))),
            const Positioned(bottom: 120, left: -50, child: _GlowCircle(size: 200, color: Color(0x227FD3C2))),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Column(
                  children: [
                    const Spacer(),
                    const AppLogo(size: 104),
                    const SizedBox(height: 30),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: AppTheme.borderGrey),
                        boxShadow: const [
                          BoxShadow(color: Color(0x140A4D8C), blurRadius: 24, offset: Offset(0, 12)),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: const [
                          _VehicleVisual(icon: Icons.electric_bike_rounded, label: 'E-Bike'),
                          SizedBox(height: 58, child: VerticalDivider(color: Color(0xFFD3E6F4))),
                          _VehicleVisual(icon: Icons.electric_scooter_rounded, label: 'E-Scooter'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Your smart EV companion for finding charging stations,\nplanning routes, and riding confidently in Lahore.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.mutedText, height: 1.5),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: () => _goToOnboarding(context),
                        child: const Text('Get Started', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.location_on_outlined, size: 16, color: AppTheme.mutedText),
                        SizedBox(width: 4),
                        Text('Lahore, Pakistan', style: TextStyle(color: AppTheme.mutedText, fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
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
        Container(
          width: 74,
          height: 74,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF6FF),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Icon(icon, size: 40, color: AppTheme.buttonBlue),
        ),
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(color: AppTheme.darkText, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
