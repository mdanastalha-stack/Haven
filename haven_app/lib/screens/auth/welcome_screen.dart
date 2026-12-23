import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/common.dart';
import '../../widgets/ui.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  /// Plays once: the emblem arrives.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// Repeats: pulse around the emblem and drifting background rings.
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the phone's "remove animations" setting.
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
      _loop.stop();
    } else {
      if (!_intro.isCompleted) _intro.forward();
      if (!_loop.isAnimating) _loop.repeat();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    super.dispose();
  }

  void _open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Light status bar icons on the dark hero.
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: SizedBox.expand(
          // The gradient covers the whole screen, so it also shows behind
          // the sheet's rounded corners.
          child: HeroPanel(
            padding: EdgeInsets.zero,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _drifting(right: -90, top: -20, size: 280, phase: 0),
                _drifting(left: -130, top: 330, size: 320, phase: math.pi),
                LayoutBuilder(
                  // Scrolls only on very short screens or with large text.
                  builder: (context, box) => SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            Expanded(child: _hero(context)),
                            _sheet(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _drifting({
    double? left,
    double? right,
    required double top,
    required double size,
    required double phase,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      child: AnimatedBuilder(
        animation: _loop,
        // Drawn once, then only moved.
        child: RepaintBoundary(child: _Ring(size: size)),
        builder: (_, child) {
          final a = _loop.value * 2 * math.pi + phase;
          return Transform.translate(
            offset: Offset(math.cos(a) * 10, math.sin(a) * 14),
            child: child,
          );
        },
      ),
    );
  }

  Widget _hero(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final arrive = CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  // Keeps the pulse from redrawing the rest of the screen.
                  child: RepaintBoundary(
                    child: SizedBox.square(
                    dimension: 230,
                    child: CustomPaint(
                      painter: _PulsePainter(_loop, _intro),
                      child: Center(
                        child: FadeTransition(
                          opacity: arrive,
                          child: ScaleTransition(
                            scale: Tween(begin: 0.6, end: 1.0).animate(arrive),
                            // The emblem itself never changes per frame.
                            child: const RepaintBoundary(
                              child: HavenLogo(
                                size: 112,
                                showName: false,
                                onDark: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ),
                ),
              ),
            ),
            FadeSlideIn(
              delay: const Duration(milliseconds: 250),
              child: Text(
                'Haven',
                style: t.displaySmall?.copyWith(
                  color: Colors.white,
                  fontSize: 44,
                ),
              ),
            ),
            const SizedBox(height: 10),
            FadeSlideIn(
              delay: const Duration(milliseconds: 360),
              child: Text(
                'Calm, trusted security for the moments that matter — from weddings to late nights out.',
                textAlign: TextAlign.center,
                style: t.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheet() {
    const points = [
      (
        Icons.verified_user_outlined,
        'Reviewed professionals',
        'Every profile is checked by our team before it goes live.',
      ),
      (
        Icons.star_outline_rounded,
        'Honest ratings',
        'Reviews come only from real, completed bookings.',
      ),
      (
        Icons.event_available_outlined,
        'Book in minutes',
        'Send a request and follow every step in the app.',
      ),
    ];
    return FadeSlideIn(
      delay: const Duration(milliseconds: 200),
      offset: 60,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
            child: Column(
              children: [
                for (final (i, p) in points.indexed)
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 420),
                    index: i * 2,
                    child: _Point(icon: p.$1, title: p.$2, text: p.$3),
                  ),
                const SizedBox(height: 18),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 800),
                  child: Pressable(
                    child: PrimaryButton(
                      label: 'Create an account',
                      onPressed: () => _open(const SignupScreen()),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 900),
                  child: Pressable(
                    child: SecondaryButton(
                      label: 'I already have an account',
                      onPressed: () => _open(const LoginScreen()),
                    ),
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

/// Soft rings that radiate from the emblem, like a protective signal.
class _PulsePainter extends CustomPainter {
  final Animation<double> loop;
  final Animation<double> intro;
  _PulsePainter(this.loop, this.intro)
    : super(repaint: Listenable.merge([loop, intro]));

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      // Two pulses per loop, spread evenly.
      final p = (loop.value * 2 + i / 3) % 1;
      canvas.drawCircle(
        center,
        62 + p * (size.width / 2 - 62),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white.withValues(
            alpha: 0.22 * (1 - p) * intro.value,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PulsePainter old) => false;
}

class _Ring extends StatelessWidget {
  final double size;
  const _Ring({required this.size});
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.05),
        width: 40,
      ),
    ),
  );
}

class _Point extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  const _Point({required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(text, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
