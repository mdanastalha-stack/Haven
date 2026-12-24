import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../state/session.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'auth/welcome_screen.dart';
import 'bouncer/bouncer_shell.dart';
import 'customer/customer_shell.dart';

/// Routes the user to the right module based on auth state and role.
class RootGate extends StatefulWidget {
  const RootGate({super.key});

  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  /// The launch animation plays through once before the splash can leave.
  bool _introDone = false;

  @override
  Widget build(BuildContext context) {
    // Cross-fades between splash, welcome and the signed-in app.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      child: _screen(context),
    );
  }

  Widget _screen(BuildContext context) {
    final session = context.watch<Session>();

    // Watching the session above starts loading while the intro plays.
    if (!_introDone || session.state == SessionState.loading) {
      return _Splash(
        played: _introDone,
        onDone: () {
          if (mounted) setState(() => _introDone = true);
        },
      );
    }

    switch (session.state) {
      case SessionState.loading: // handled above
        return const SizedBox.shrink();
      case SessionState.signedOut:
        return const WelcomeScreen();
      case SessionState.signedIn:
        final user = session.user;
        if (user == null) {
          return const _Notice(
            icon: Icons.hourglass_top_rounded,
            title: 'Setting up your space',
            message: 'Just a moment while we prepare your account.',
            showSpinner: true,
          );
        }
        if (!user.isActive) {
          return const _Notice(
            icon: Icons.pause_circle_outline,
            title: 'Your account is paused',
            message:
                'Our team has temporarily paused this account. If you think this is a mistake, please reach out to support — we\'re happy to help.',
          );
        }
        return switch (user.role) {
          UserRole.customer => const CustomerShell(),
          UserRole.bouncer => const BouncerShell(),
          UserRole.agency || UserRole.admin => const _Notice(
            icon: Icons.desktop_windows_outlined,
            title: 'Use the web dashboard',
            message:
                'Agency and admin accounts use the GuardLink web dashboard. This app is for booking security — sign out here and head to the dashboard to manage your work.',
          ),
        };
    }
  }
}

class _Splash extends StatefulWidget {
  /// True once the intro has been shown, so later loading doesn't replay it.
  final bool played;
  final VoidCallback onDone;
  const _Splash({required this.played, required this.onDone});

  @override
  State<_Splash> createState() => _SplashState();
}

// Android's launch screen shows only the amber dot, in this same spot. The G
// then draws out of the dot and the name floats up letter by letter.
class _SplashState extends State<_Splash> with TickerProviderStateMixin {
  static const _word = 'GuardLink';

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
    value: widget.played ? 1 : 0,
    // Plays even if the phone has system animations turned down or off.
    animationBehavior: AnimationBehavior.preserve,
  );

  /// The dot breathes if the app is still loading after the intro.
  late final AnimationController _wait = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    if (widget.played) {
      _wait.repeat(reverse: true);
    } else {
      _play();
    }
  }

  /// Starts only once the screen is really visible: after Flutter's first
  /// frame is drawn and Android's launch screen has had time to leave.
  Future<void> _play() async {
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    await _c.forward();
    if (!mounted) return;
    _wait.repeat(reverse: true);
    widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    _wait.dispose();
    super.dispose();
  }

  double _part(double from, double to, Curve curve) =>
      curve.transform(((_c.value - from) / (to - from)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.displaySmall?.copyWith(color: Colors.white);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: HavenColors.ink,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: HavenColors.ink,
        body: SizedBox.expand(
          child: AnimatedBuilder(
            animation: Listenable.merge([_c, _wait]),
            builder: (_, _) => Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.square(
                  dimension: 165,
                  child: CustomPaint(
                    painter: _FromDotPainter(
                      _part(0, 0.65, Curves.easeInOut),
                      _wait.value,
                    ),
                  ),
                ),
                // Top padding moves the name below the emblem.
                Padding(
                  padding: const EdgeInsets.only(top: 230),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < _word.length; i++) _letter(i, style),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _letter(int i, TextStyle? style) {
    final from = 0.5 + i * 0.04;
    final t = _part(from, from + 0.18, Curves.easeOut);
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, 28 * (1 - t)),
        child: Text(_word[i], style: style),
      ),
    );
  }
}

/// The emblem on its 100×100 grid, drawn outwards starting at the dot.
class _FromDotPainter extends CustomPainter {
  final double progress;
  final double pulse;
  const _FromDotPainter(this.progress, this.pulse);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);

    // Out from the dot, then round the ring.
    final path = Path()
      ..moveTo(52, 50)
      ..lineTo(84, 50)
      ..arcTo(
        Rect.fromCircle(center: const Offset(50, 50), radius: 34),
        0,
        5.533,
        false,
      );
    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    if (progress > 0) {
      for (final m in path.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * progress), line);
      }
    }

    // Painted last, so the line appears to come from underneath it.
    canvas.drawCircle(
      const Offset(52, 50),
      10 + 2 * pulse,
      Paint()..color = HavenColors.amber,
    );
  }

  @override
  bool shouldRepaint(covariant _FromDotPainter old) =>
      old.progress != progress || old.pulse != pulse;
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final bool showSpinner;
  const _Notice({
    required this.icon,
    required this.title,
    required this.message,
    this.showSpinner = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: EmptyState(icon: icon, title: title, message: message),
              ),
              if (showSpinner)
                const Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: CircularProgressIndicator(color: HavenColors.sage),
                ),
              OutlinedButton(
                onPressed: () => context.read<AuthService>().signOut(),
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
