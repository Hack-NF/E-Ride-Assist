import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  static const _slides = <_SlideData>[
    _SlideData(
      icon: Icons.ev_station_rounded,
      title: 'Find Charging Stations',
      description: 'Discover nearby EV charging points across Lahore and plan every ride with confidence.',
      color: Color(0xFF0B79E5),
      accent: Color(0xFFDFF0FF),
    ),
    _SlideData(
      icon: Icons.battery_charging_full_rounded,
      title: 'Track Battery & Range',
      description: 'See your battery status and estimated range so you always know when to charge next.',
      color: Color(0xFF1A8F6A),
      accent: Color(0xFFE3F6EF),
    ),
    _SlideData(
      icon: Icons.route_rounded,
      title: 'Smart Route Assistance',
      description: 'Get guided support to reach the right station on time with a smoother, greener trip.',
      color: Color(0xFF0A6FA8),
      accent: Color(0xFFE7F5FF),
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const LoginScreen()));
  }

  void _next() {
    if (_index == _slides.length - 1) {
      _goToLogin();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _slides.length - 1;
    final slide = _slides[_index];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.screenSkyGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.borderGrey)),
                      child: Text('Step ${_index + 1} of ${_slides.length}', style: const TextStyle(color: AppTheme.mutedText, fontWeight: FontWeight.w600, fontSize: 12)),
                    ),
                    const Spacer(),
                    TextButton(onPressed: _goToLogin, child: const Text('Skip')),
                  ],
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _slides.length,
                    onPageChanged: (value) => setState(() => _index = value),
                    itemBuilder: (context, i) => _Slide(data: _slides[i]),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slides.length, (i) {
                    final active = i == _index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: active ? 26 : 8,
                      decoration: BoxDecoration(color: active ? slide.color : const Color(0xFFBFD7E8), borderRadius: BorderRadius.circular(8)),
                    );
                  }),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: _next,
                    style: FilledButton.styleFrom(backgroundColor: slide.color),
                    child: Text(isLast ? 'Continue to Login' : 'Next', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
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

class _SlideData {
  const _SlideData({required this.icon, required this.title, required this.description, required this.color, required this.accent});
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final Color accent;
}

class _Slide extends StatelessWidget {
  const _Slide({required this.data});
  final _SlideData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 210,
            height: 210,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [data.accent, Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight),
              border: Border.all(color: Colors.white),
              boxShadow: [BoxShadow(color: data.color.withValues(alpha: 0.16), blurRadius: 28, offset: const Offset(0, 16))],
            ),
            child: Icon(data.icon, size: 96, color: data.color),
          ),
          const SizedBox(height: 38),
          Text(data.title, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: AppTheme.darkText)),
          const SizedBox(height: 14),
          Text(data.description, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge?.copyWith(color: AppTheme.mutedText, height: 1.6)),
        ],
      ),
    );
  }
}
