import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../auth/presentation/auth_session_provider.dart';

/// Halaman ubah password pengguna (`POST /api/v1/change-password`).
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSaving = false;
  String? _errorMessage;
  String? _currentPasswordError;
  String? _newPasswordError;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _errorMessage = null;
      _currentPasswordError = null;
      _newPasswordError = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      final message = await ref
          .read(authSessionProvider.notifier)
          .changePassword(
            currentPassword: _currentPasswordController.text,
            password: _newPasswordController.text,
            passwordConfirmation: _confirmPasswordController.text,
          );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      context.pop();
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
        _currentPasswordError = error.firstFieldError('current_password');
        _newPasswordError = error.firstFieldError('password');
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal memperbarui password. Silakan coba lagi.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(WasanaSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: WasanaSpacing.maxCompactWidth,
              ),
              child: Form(
                key: _formKey,
                child: AppCard(
                  padding: const EdgeInsets.all(WasanaSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (_errorMessage != null) ...<Widget>[
                        Container(
                          padding: const EdgeInsets.all(WasanaSpacing.sm),
                          decoration: BoxDecoration(
                            color: WasanaColors.errorSoft,
                            borderRadius: WasanaRadii.inputRadius,
                          ),
                          child: Text(
                            _errorMessage!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: WasanaColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        const SizedBox(height: WasanaSpacing.md),
                      ],
                      PasswordField(
                        controller: _currentPasswordController,
                        label: 'Password Saat Ini',
                        hintText: 'Masukkan password lama Anda',
                        textInputAction: TextInputAction.next,
                        enabled: !_isSaving,
                        errorText: _currentPasswordError,
                        validator: (val) =>
                            Validators.requiredField(val, 'Password saat ini'),
                      ),
                      const SizedBox(height: WasanaSpacing.md),
                      PasswordField(
                        controller: _newPasswordController,
                        label: 'Password Baru',
                        hintText: 'Minimal 8 karakter (huruf & angka)',
                        textInputAction: TextInputAction.next,
                        enabled: !_isSaving,
                        errorText: _newPasswordError,
                        validator: Validators.password,
                      ),
                      const SizedBox(height: WasanaSpacing.md),
                      PasswordField(
                        controller: _confirmPasswordController,
                        label: 'Konfirmasi Password Baru',
                        hintText: 'Ulangi password baru',
                        textInputAction: TextInputAction.done,
                        enabled: !_isSaving,
                        validator: (val) => Validators.confirmPassword(
                          val,
                          _newPasswordController.text,
                        ),
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: WasanaSpacing.lg),
                      PrimaryButton(
                        label: 'Simpan Password Baru',
                        icon: Icons.lock_reset_rounded,
                        isLoading: _isSaving,
                        onPressed: _submit,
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
