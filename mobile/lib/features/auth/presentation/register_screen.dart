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

/// Halaman registrasi akun calon pengantin (`role = customer`).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSubmitting = false;
  String? _errorMessage;
  String? _nameError;
  String? _phoneError;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _errorMessage = null;
      _nameError = null;
      _phoneError = null;
      _emailError = null;
      _passwordError = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final outcome = await ref
          .read(authSessionProvider.notifier)
          .register(
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            email: _emailController.text.trim().isEmpty
                ? null
                : _emailController.text.trim(),
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
          );

      if (!mounted) {
        return;
      }

      if (outcome.hasAuthenticatedSession) {
        ref.read(guestEnteredFromWelcomeProvider.notifier).clear();
        context.go(AppRoutes.home);
      } else {
        context.go(AppRoutes.login);
      }
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
        _nameError = error.firstFieldError('name');
        _phoneError = error.firstFieldError('phone');
        _emailError = error.firstFieldError('email');
        _passwordError = error.firstFieldError('password');
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Registrasi belum berhasil. Silakan coba lagi.';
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
    final cameFromLogin = GoRouterState.of(context).extra == 'fromLogin';

    void handleBack() {
      navigateBackOrFallback(context, fallbackRoute: AppRoutes.welcome);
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
          title: const Text('Daftar Akun'),
          leading: IconButton(
            tooltip: 'Kembali',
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
                      AppCard(
                        padding: const EdgeInsets.all(WasanaSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              'Buat Akun Calon Pengantin',
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: WasanaSpacing.xxs),
                            Text(
                              'Lengkapi data berikut untuk melakukan pemesanan dan memantau status booking Anda.',
                              style: theme.textTheme.bodySmall,
                            ),
                            if (_errorMessage != null) ...<Widget>[
                              const SizedBox(height: WasanaSpacing.md),
                              Container(
                                padding: const EdgeInsets.all(WasanaSpacing.sm),
                                decoration: BoxDecoration(
                                  color: WasanaColors.errorSoft,
                                  borderRadius: WasanaRadii.inputRadius,
                                  border: Border.all(
                                    color: WasanaColors.error.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  _errorMessage!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: WasanaColors.error,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: WasanaSpacing.lg),
                            AppTextField(
                              controller: _nameController,
                              label: 'Nama Lengkap',
                              hintText: 'Contoh: Aulia Putri',
                              prefixIcon: Icons.person_outline_rounded,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              enabled: !_isSubmitting,
                              errorText: _nameError,
                              validator: Validators.fullName,
                            ),
                            const SizedBox(height: WasanaSpacing.md),
                            AppTextField(
                              controller: _phoneController,
                              label: 'Nomor WhatsApp',
                              hintText: 'Contoh: 081234567890',
                              helperText: 'Akan dinormalisasi otomatis ke format 628...',
                              prefixIcon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              enabled: !_isSubmitting,
                              errorText: _phoneError,
                              validator: Validators.phoneNumber,
                            ),
                            const SizedBox(height: WasanaSpacing.md),
                            AppTextField(
                              controller: _emailController,
                              label: 'Email (Opsional)',
                              hintText: 'nama@email.com',
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              enabled: !_isSubmitting,
                              errorText: _emailError,
                              validator: (value) =>
                                  Validators.email(value, isRequired: false),
                            ),
                            const SizedBox(height: WasanaSpacing.md),
                            PasswordField(
                              controller: _passwordController,
                              label: 'Password',
                              hintText: 'Minimal 8 karakter (huruf & angka)',
                              textInputAction: TextInputAction.next,
                              enabled: !_isSubmitting,
                              errorText: _passwordError,
                              validator: Validators.password,
                            ),
                            const SizedBox(height: WasanaSpacing.md),
                            PasswordField(
                              controller: _confirmPasswordController,
                              label: 'Konfirmasi Password',
                              hintText: 'Ulangi password yang sama',
                              textInputAction: TextInputAction.done,
                              enabled: !_isSubmitting,
                              validator: (value) => Validators.confirmPassword(
                                value,
                                _passwordController.text,
                              ),
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: WasanaSpacing.lg),
                            PrimaryButton(
                              label: 'Daftar Sekarang',
                              icon: Icons.check_rounded,
                              isLoading: _isSubmitting,
                              onPressed: _submit,
                            ),
                            const AppDivider(label: 'sudah punya akun?'),
                            OutlineButton(
                              label: 'Masuk Akun',
                              onPressed: _isSubmitting
                                  ? null
                                  : () {
                                      if (cameFromLogin && context.canPop()) {
                                        context.pop();
                                      } else {
                                        context.push(AppRoutes.login);
                                      }
                                    },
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
