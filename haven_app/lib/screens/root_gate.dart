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
class RootGate extends StatelessWidget {
  const RootGate({super.key});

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

    switch (session.state) {
      case SessionState.loading:
        return const _Splash();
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
  const _Splash();

  @override
  State<_Splash> createState() => _SplashState();
}

// The emblem matches the native launch screen (colour, size and position), so
// the hand-over from Android to Flutter is invisible. Only the ripple and the
// name animate, and neither one delays loading.
class _SplashState extends State<_Splash> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  late final Animation<double> _name = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.7, curve: Curves.easeOutCubic),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          child: Stack(
            alignment: Alignment.center,
            children: [
              const HavenLogo(size: 165, showName: false, onDark: true),
              // Ripple from the amber dot, which sits 2% right of centre.
              Transform.translate(
                offset: const Offset(3.3, 0),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, _) {
                    final t = Curves.easeOut.transform(_controller.value);
                    return Container(
                      width: 33 + 47 * t,
                      height: 33 + 47 * t,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: HavenColors.amber.withValues(alpha: 1 - t),
                          width: 2,
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Top padding moves the name below the emblem.
              Padding(
                padding: const EdgeInsets.only(top: 230),
                child: FadeTransition(
                  opacity: _name,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.35),
                      end: Offset.zero,
                    ).animate(_name),
                    child: Text(
                      'GuardLink',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
