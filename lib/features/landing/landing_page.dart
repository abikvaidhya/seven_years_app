import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/biometric_service.dart';

/// Landing / splash that:
/// 1. Checks biometric if enabled
/// 2. Loads session + profile from Supabase
/// 3. Routes to auth or main shell
class LandingPage extends ConsumerStatefulWidget {
  const LandingPage({super.key});

  @override
  ConsumerState<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends ConsumerState<LandingPage> {
  String _status = 'Preparing…';
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _bootstrap();
    });
  }

  Future<void> _bootstrap() async {
    try {
      setState(() => _status = 'Checking secure lock…');

      final biometricOk = await BiometricService.instance.authenticate(
        reason: 'Unlock ${AppConstants.appName}',
      );
      if (!biometricOk) {
        setState(() {
          _status = 'Authentication required';
          _hasError = true;
        });
        return;
      }

      setState(() => _status = 'Loading your account…');

      // Trigger auth state load
      await ref.read(authProvider.notifier).initialize();

      if (!mounted) return;

      final authState = ref.read(authProvider);
      if (authState.isAuthenticated) {
        setState(() => _status = 'Almost ready…');
        await Future.delayed(300.ms);
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(
          authState.isProfileComplete
              ? AppRouter.matching
              : AppRouter.profileEdit,
        );
      } else {
        Navigator.of(context).pushReplacementNamed(AppRouter.auth);
      }
    } catch (e) {
      debugPrint('Landing bootstrap error: $e');
      if (mounted) {
        setState(() {
          _status = 'Something went wrong. Tap to retry.';
          _hasError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [AppTheme.surfaceDark, const Color(0xFF2A2540)]
                : [AppTheme.surfaceLight, const Color(0xFFF0EBF8)],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo placeholder
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  size: 48,
                  color: AppTheme.primary,
                ),
              )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .scale(begin: const Offset(0.8, 0.8)),
              const Gap(28),
              Text(
                AppConstants.appName,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: AppTheme.primary,
                ),
              ).animate().fadeIn(delay: 200.ms),
              const Gap(8),
              Text(
                AppConstants.appTagline,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[600],
                      letterSpacing: 0.5,
                    ),
              ).animate().fadeIn(delay: 350.ms),
              const Gap(56),
              if (!_hasError)
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppTheme.primary,
                  ),
                ).animate().fadeIn(delay: 500.ms)
              else
                TextButton(
                  onPressed: () {
                    setState(() {
                      _hasError = false;
                      _status = 'Preparing…';
                    });
                    _bootstrap();
                  },
                  child: const Text('Retry'),
                ),
              const Gap(16),
              Text(
                _status,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: _hasError ? AppTheme.error : Colors.grey[600],
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
