import 'package:flutter/material.dart';
import '../auth/login_screen.dart';
import '../splash/splash_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.initialPage = 0});
  final int initialPage;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _controller = PageController(
    initialPage: widget.initialPage,
  );
  int _index = 0;

  static const _pages = <String>[
    'assets/images/m3.png', // Find Station
    'assets/images/m5.png', // Check Availability
    'assets/images/m6.png', // Plan Route
  ];

  static const _titles = <String>[
    'Find Nearby Charging Stations',
    'Check Station Availability',
    'Plan Your Smart Route',
  ];

  static const _subtitles = <String>[
    'Discover EV charging stations around you.',
    'View real-time status and amenities.',
    'Follow guided directions on your route.',
  ];

  @override
  void initState() {
    super.initState();
    _index = widget.initialPage.clamp(0, _pages.length - 1);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  void _onBack() {
    if (_index == 0) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const SplashScreen()),
      );
    } else {
      _controller.previousPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    }
  }

  void _onNext() {
    if (_index == _pages.length - 1) {
      _goLogin();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;
    final isFindSlide = _index == 0;

    return Scaffold(
      backgroundColor: const Color(0xFFEBF6FF),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final frameWidth = constraints.maxWidth < 440
              ? constraints.maxWidth
              : 440.0;

          return Center(
            child: SizedBox(
              width: frameWidth,
              height: constraints.maxHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (_, i) {
                      final slideIsFind = i == 0;
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            _pages[i],
                            fit: BoxFit.contain,
                            alignment: Alignment.topCenter,
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFFEBF6FF),
                              alignment: Alignment.center,
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                'Asset load nahi hua:\n${_pages[i]}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF083B66),
                                ),
                              ),
                            ),
                          ),
                          SafeArea(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  94,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _titles[i],
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: slideIsFind ? 20 : 18,
                                        fontWeight: FontWeight.w900,
                                        color: slideIsFind
                                            ? Colors.white
                                            : const Color(0xFF083B66),
                                        shadows: [
                                          Shadow(
                                            color: slideIsFind
                                                ? const Color(0xCC000000)
                                                : Colors.white,
                                            blurRadius: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _subtitles[i],
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: slideIsFind
                                            ? Colors.white
                                            : const Color(0xFF284D69),
                                        shadows: [
                                          Shadow(
                                            color: slideIsFind
                                                ? const Color(0xCC000000)
                                                : Colors.white,
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  SafeArea(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(_pages.length, (i) {
                                final active = i == _index;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  width: active ? 14 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? const Color(0xFF0B79E5)
                                        : const Color(0xFFC5DFF2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: isFindSlide ? 36 : 42,
                                    child: OutlinedButton(
                                      onPressed: _onBack,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(
                                          0xFF0B79E5,
                                        ),
                                        backgroundColor: Colors.white
                                            .withValues(alpha: 0.94),
                                        side: const BorderSide(
                                          color: Color(0xFF0B79E5),
                                          width: 1.2,
                                        ),
                                        shape: const StadiumBorder(),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          'Back',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: SizedBox(
                                    height: isFindSlide ? 36 : 42,
                                    child: FilledButton(
                                      onPressed: _onNext,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF0B79E5,
                                        ),
                                        foregroundColor: Colors.white,
                                        shape: const StadiumBorder(),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          isLast ? 'Login' : 'Next',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
