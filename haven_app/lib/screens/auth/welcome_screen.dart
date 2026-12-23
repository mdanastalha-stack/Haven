import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/common.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

const _night = Color(0xFF0B1020);
const _amber = Color(0xFFF2A93B);

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (_c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Animation<double> _at(double from, [double length = 0.25]) => CurvedAnimation(
    parent: _c,
    curve: Interval(from, from + length, curve: Curves.easeOutCubic),
  );

  Widget _reveal(double from, Widget child) => FadeTransition(
    opacity: _at(from),
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(_at(from)),
      child: child,
    ),
  );

  /// One stop on the link, with the line leading to the next.
  Widget _step(double from, IconData icon, String title, String text) {
    final t = Theme.of(context).textTheme;
    final last = from > 0.7;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _reveal(
          from,
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _amber, width: 1.5),
                ),
                child: Icon(icon, color: _amber, size: 21),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: t.titleSmall?.copyWith(color: Colors.white),
                    ),
                    Text(
                      text,
                      style: t.bodySmall?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!last)
          Padding(
            padding: const EdgeInsets.only(left: 21),
            child: ScaleTransition(
              alignment: Alignment.topCenter,
              scale: _at(from + 0.08, 0.15),
              child: Container(width: 2, height: 24, color: _amber),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final headline = t.displaySmall?.copyWith(
      color: Colors.white,
      fontSize: 40,
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AnimatedBuilder(
              animation: _c,
              builder: (_, _) => HavenLogo(
                size: 48,
                showName: false,
                onDark: true,
                progress: (_c.value / 0.5).clamp(0.0, 1.0),
              ),
            ),
            const SizedBox(width: 12),
            _reveal(
              0.2,
              Text(
                'GuardLink',
                style: t.titleLarge?.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
        const Spacer(),
        const SizedBox(height: 32),
        _reveal(
          0.25,
          Text.rich(
            const TextSpan(
              text: 'Your guard,\n',
              children: [
                TextSpan(
                  text: 'one link away.',
                  style: TextStyle(color: _amber),
                ),
              ],
            ),
            style: headline,
          ),
        ),
        const SizedBox(height: 12),
        _reveal(
          0.33,
          Text(
            'Calm, trusted security for the moments that matter — from weddings to late nights out.',
            style: t.bodyLarge?.copyWith(color: Colors.white70),
          ),
        ),
        const Spacer(),
        const SizedBox(height: 32),
        _step(
          0.42,
          Icons.verified_user_outlined,
          'Reviewed professionals',
          'Every profile is checked by our team before it goes live.',
        ),
        _step(
          0.58,
          Icons.star_outline_rounded,
          'Honest ratings',
          'Reviews come only from real, completed bookings.',
        ),
        _step(
          0.72,
          Icons.event_available_outlined,
          'Book in minutes',
          'Send a request and follow every step in the app.',
        ),
        const SizedBox(height: 32),
        _reveal(
          0.75,
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _amber,
              foregroundColor: _night,
            ),
            onPressed: () => _open(const SignupScreen()),
            child: const Text('Create an account'),
          ),
        ),
        const SizedBox(height: 4),
        _reveal(
          0.75,
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => _open(const LoginScreen()),
            child: const Text('I already have an account'),
          ),
        ),
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: _night,
      ),
      child: Scaffold(
        backgroundColor: _night,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (_, box) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
