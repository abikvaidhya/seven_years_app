import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/settings_provider.dart';
import 'features/debug/api_log_overlay.dart';

class SevenYearsApp extends ConsumerWidget {
  const SevenYearsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Seven Years',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      onGenerateRoute: AppRouter.onGenerateRoute,
      initialRoute: AppRouter.landing,
      builder: (context, child) {
        // Global text scale clamp + font family fallback
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.of(context).textScaler.scale(1.0).clamp(0.85, 1.15),
            ),
          ),
          child: ApiLogOverlay(
            child: DefaultTextStyle(
              style: GoogleFonts.plusJakartaSans(),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}
