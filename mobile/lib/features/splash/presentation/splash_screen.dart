import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/wasana_wordmark.dart';
import '../../auth/presentation/auth_session_provider.dart';

/// Splash screen WASANA Mobile dengan animasi fade-in halus
/// dan pemulihan sesi awal sebelum mengarahkan ke rute yang tepat.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _bootstrapSession();
      }
    });
  }

  Future<void> _bootstrapSession() async {
    final delay = ref.read(splashDurationProvider);
    final restoreFuture = ref
        .read(authSessionProvider.notifier)
        .restoreSession();

    if (delay > Duration.zero) {
      final completer = Completer<void>();
      _navigationTimer = Timer(delay, () {
        if (!completer.isCompleted) {
          completer.complete();
        }
      });
      await Future.wait(<Future<void>>[restoreFuture, completer.future]);
    } else {
      await restoreFuture;
    }

    if (!mounted) {
      return;
    }

    final authState = ref.read(authSessionProvider);
    if (authState.isAdmin) {
      context.go(AppRoutes.adminDashboard);
      return;
    }
    if (authState.isCustomer) {
      context.go(AppRoutes.home);
      return;
    }
    context.go(AppRoutes.welcome);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WasanaColors.primaryBlack,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(WasanaSpacing.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const <Widget>[
                    WasanaWordmark(
                      tone: WasanaWordmarkTone.lightOnDark,
                      showMonogram: true,
                      showSubtitle: true,
                      showTagline: true,
                      titleFontSize: 32,
                    ),
                    SizedBox(height: WasanaSpacing.xxl),
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          WasanaColors.champagneGold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
