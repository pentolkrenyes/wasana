import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exceptions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/navigation_back_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/wasana_widgets.dart';
import 'auth_session_provider.dart';

/// Halaman Login WASANA Mobile untuk Customer (dan Admin menuju Admin Console).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.initialMessage});

  final String? initialMessage;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSubmitting = false;
  String? _errorMessage;
  String? _identifierFieldError;
  String? _passwordFieldError;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateIdentifier(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return 'Nomor WhatsApp atau email wajib diisi';
    }
    if (raw.contains('@')) {
      return Validators.email(raw, isRequired: true);
    }
    return Validators.phoneNumber(raw);
  }

  Future<void> _submit() async {
    setState(() {
      _errorMessage = null;
      _identifierFieldError = null;
      _passwordFieldError = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final user = await ref
          .read(authSessionProvider.notifier)
          .login(
            identifier: _identifierController.text.trim(),
            password: _passwordController.text,
          );

      if (!mounted) {
        return;
      }

      if (user.isAdmin) {
        ref.read(guestEnteredFromWelcomeProvider.notifier).clear();
        context.go(AppRoutes.adminDashboard);
      } else {
        ref.read(guestEnteredFromWelcomeProvider.notifier).clear();
        context.go(AppRoutes.home);
      }
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
        _identifierFieldError = error.firstFieldError('identifier');
        _passwordFieldError = error.firstFieldError('password');
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Gagal memproses login. Silakan coba lagi.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    void handleBack() {
      navigateBackOrFallback(context, fallbackRoute: AppRoutes.home);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          handleBack();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Masuk Akun'),
          leading: IconButton(
            tooltip: 'Kembali ke Beranda',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: handleBack,
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(WasanaSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: WasanaSpacing.maxCompactWidth,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const WasanaWordmark(
                        tone: WasanaWordmarkTone.darkOnLight,
                        showMonogram: true,
                        showSubtitle: true,
                        titleFontSize: 28,
                      ),
                      const SizedBox(height: WasanaSpacing.xl),
                      AppCard(
                        padding: const EdgeInsets.all(WasanaSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              'Selamat Datang Kembali',
                              style: theme.textTheme.headlineSmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: WasanaSpacing.xxs),
                            Text(
                              'Masuk menggunakan nomor WhatsApp atau email akun WASANA Anda.',
                              style: theme.textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                            if (widget.initialMessage != null &&
                                widget.initialMessage!
                                    .trim()
                                    .isNotEmpty) ...<Widget>[
                              const SizedBox(height: WasanaSpacing.md),
                              _InlineFeedbackBanner(
                                message: widget.initialMessage!,
                                isSuccess: true,
                              ),
                            ],
                            if (_errorMessage != null) ...<Widget>[
                              const SizedBox(height: WasanaSpacing.md),
                              _InlineFeedbackBanner(
                                message: _errorMessage!,
                                isSuccess: false,
                              ),
                            ],
                            const SizedBox(height: WasanaSpacing.lg),
                            AppTextField(
                              controller: _identifierController,
                              label: 'Nomor WhatsApp atau Email',
                              hintText: '081234567890 atau nama@email.com',
                              prefixIcon: Icons.alternate_email_rounded,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              enabled: !_isSubmitting,
                              errorText: _identifierFieldError,
                              validator: _validateIdentifier,
                            ),
                            const SizedBox(height: WasanaSpacing.md),
                            PasswordField(
                              controller: _passwordController,
                              label: 'Password',
                              hintText: 'Masukkan password Anda',
                              textInputAction: TextInputAction.done,
                              enabled: !_isSubmitting,
                              errorText: _passwordFieldError,
                              validator: (value) =>
                                  Validators.requiredField(value, 'Password'),
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: WasanaSpacing.lg),
                            PrimaryButton(
                              label: 'Masuk',
                              icon: Icons.login_rounded,
                              isLoading: _isSubmitting,
                              onPressed: _submit,
                            ),
                            const AppDivider(label: 'atau'),
                            OutlineButton(
                              label: 'Daftar Akun Calon Pengantin',
                              icon: Icons.person_add_alt_1_outlined,
                              onPressed: _isSubmitting
                                  ? null
                                  : () => context.push(
                                      AppRoutes.register,
                                      extra: 'fromLogin',
                                    ),
                            ),
                            const SizedBox(height: WasanaSpacing.sm),
                            TextButton(
                              onPressed: _isSubmitting
                                  ? null
                                  : () {
                                      ref
                                          .read(
                                            guestEnteredFromWelcomeProvider
                                                .notifier,
                                          )
                                          .markFromWelcome();
                                      context.go(AppRoutes.home);
                                    },
                              child: Text(
                                'Jelajahi Layanan Tanpa Login',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: WasanaColors.darkBrown,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _InlineFeedbackBanner extends StatelessWidget {
  const _InlineFeedbackBanner({required this.message, required this.isSuccess});

  final String message;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final background = isSuccess
        ? WasanaColors.successSoft
        : WasanaColors.errorSoft;
    final foreground = isSuccess ? WasanaColors.success : WasanaColors.error;

    return Container(
      padding: const EdgeInsets.all(WasanaSpacing.sm),
      decoration: BoxDecoration(
        color: background,
        borderRadius: WasanaRadii.inputRadius,
        border: Border.all(color: foreground.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            isSuccess
                ? Icons.check_circle_outline_rounded
                : Icons.error_outline_rounded,
            size: 18,
            color: foreground,
          ),
          const SizedBox(width: WasanaSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
