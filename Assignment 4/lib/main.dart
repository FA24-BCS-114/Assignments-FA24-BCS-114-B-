import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/academic_constants.dart';
import 'core/theme/veritas_theme.dart';
import 'data/local/local_database.dart';
import 'features/splash/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LocalDatabase.ensureInitializedForPlatform();
  runApp(const ProviderScope(child: VeritasRegApp()));
}

class VeritasRegApp extends StatelessWidget {
  const VeritasRegApp({
    super.key,
    this.home,
  });

  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AcademicConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: VeritasTheme.buildTheme(),
      home: home ?? const SplashScreen(),
    );
  }
}
