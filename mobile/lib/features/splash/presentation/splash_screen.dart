import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../core/config/asset_config.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/auth_session_provider.dart';

/// Animated splash screen resmi WASANA dengan background cream `#F9F4EA`,
/// logo resmi beranimasi fade + scale, dan indikator loading 3 titik cokelat/gold.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final AnimationController _dotsController;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeOutCubic,
    );
    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _introController, curve: Curves.easeOutCubic),
    );
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    )..repeat();

    _introController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _bootstrapSession();
      }
    });
  }

  Future<void> _bootstrapSession() async {
    final delay = ref.read(splashDurationProvider);
    final notifier = ref.read(authSessionProvider.notifier);

    try {
      final restoreFuture = notifier.restoreSession().catchError((
        Object _,
      ) async {
        await notifier.clearSession().catchError((Object _) {});
      });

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
    } catch (_) {
      // Penanganan fallback di bawah mencegah infinite loading.
    }

    if (!mounted) {
      return;
    }

    var authState = ref.read(authSessionProvider);
    if (authState.status == AuthStatus.initializing) {
      try {
        await notifier.clearSession();
      } catch (_) {}
      if (!mounted) {
        return;
      }
      authState = ref.read(authSessionProvider);
    }

    final router = GoRouter.maybeOf(context);
    if (router == null) {
      return;
    }

    if (authState.isAdmin) {
      router.go(AppRoutes.adminDashboard);
      return;
    }
    if (authState.isCustomer) {
      router.go(AppRoutes.home);
      return;
    }
    router.go(AppRoutes.welcome);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _introController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WasanaColors.brandCream,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(WasanaSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Image.asset(
                      AssetConfig.foregroundLogoAssetPath,
                      key: const Key('splash-official-logo'),
                      width: 220,
                      height: 220,
                      fit: BoxFit.contain,
                      semanticLabel: AppConstants.appName,
                      errorBuilder: (_, _, _) => Text(
                        AppConstants.appName,
                        style: TextStyle(
                          fontFamily: WasanaTypography.displayFontFamily,
                          fontFamilyFallback:
                              WasanaTypography.displayFontFallback,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4.5,
                          color: WasanaColors.brandDarkBrown,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: WasanaSpacing.xl),
                Semantics(
                  label: 'Memuat aplikasi WASANA',
                  child: _BrandThreeDotLoader(controller: _dotsController),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandThreeDotLoader extends StatelessWidget {
  const _BrandThreeDotLoader({required this.controller});

  final AnimationController controller;

  static const List<Color> _dotColors = <Color>[
    WasanaColors.brandDarkBrown,
    WasanaColors.brandGold,
    WasanaColors.brandDarkBrown,
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      key: const Key('splash-loading-dots'),
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List<Widget>.generate(3, (index) {
            final shifted = (controller.value - index * 0.22) % 1.0;
            final wave = math.sin(shifted * math.pi * 2);
            final pulse = (wave + 1.0) * 0.5;
            final dy = -4.0 * math.max(0.0, wave);
            final scale = 0.82 + 0.34 * pulse;
            final opacity = 0.45 + 0.55 * pulse;

            return Padding(
              padding: EdgeInsets.only(right: index < 2 ? 10 : 0),
              child: Transform.translate(
                offset: Offset(0, dy),
                child: Transform.scale(
                  scale: scale,
                  child: Opacity(
                    opacity: opacity,
                    child: Container(
                      key: Key('splash-dot-$index'),
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: _dotColors[index],
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
