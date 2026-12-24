import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'screens/root_gate.dart';
import 'services/auth_service.dart';
import 'state/session.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Not awaited: the splash appears and animates while Firebase starts.
  final firebaseReady = Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(HavenApp(firebaseReady: firebaseReady));
}

class HavenApp extends StatelessWidget {
  final Future<void>? firebaseReady;
  const HavenApp({super.key, this.firebaseReady});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        ChangeNotifierProvider(
          create: (c) =>
              Session(c.read<AuthService>(), ready: firebaseReady),
        ),
      ],
      child: MaterialApp(
        title: 'GuardLink',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        // Default system bar look; dark screens override it while shown.
        builder: (_, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
            systemNavigationBarColor: Colors.white,
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
          child: child!,
        ),
        home: const RootGate(),
      ),
    );
  }
}
