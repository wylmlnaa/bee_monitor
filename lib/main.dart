import 'package:flutter/material.dart';

import 'core/theme/bee_colors.dart';
import 'features/auth/login_page.dart';

void main() => runApp(const BeeApp());

class BeeApp extends StatelessWidget {
  const BeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: BeeColors.forest,
      primary: BeeColors.forestDark,
      onPrimary: Colors.white,
      secondary: BeeColors.honey,
      onSecondary: BeeColors.brownDark,
      surface: BeeColors.surface,
      onSurface: BeeColors.brownDark,
      error: BeeColors.errorFg,
    );

    return MaterialApp(
      title: 'Bee Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: BeeColors.surface,
        splashFactory: InkRipple.splashFactory,
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: BeeColors.forestDark,
          selectionColor: BeeColors.forest.withAlpha(55),
          selectionHandleColor: BeeColors.forestDark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: BeeColors.brownDark,
          elevation: 0,
        ),
      ),
      home: const LoginPage(),
    );
  }
}
