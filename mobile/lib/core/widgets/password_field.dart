import 'package:material_ui/material_ui.dart';

import 'app_text_field.dart';

/// Input password dengan tombol tampil/sembunyikan dan label aksesibilitas.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.controller,
    this.label = 'Password',
    this.hintText = 'Masukkan password',
    this.helperText,
    this.errorText,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.textInputAction,
    this.autofillHints = const <String>[AutofillHints.password],
    this.enabled = true,
  });

  final TextEditingController? controller;
  final String label;
  final String hintText;
  final String? helperText;
  final String? errorText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool enabled;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: widget.controller,
      label: widget.label,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      enabled: widget.enabled,
      prefixIcon: Icons.lock_outline_rounded,
      obscureText: _obscured,
      suffixIcon: IconButton(
        tooltip: _obscured ? 'Tampilkan password' : 'Sembunyikan password',
        onPressed: () {
          setState(() {
            _obscured = !_obscured;
          });
        },
        icon: Icon(
          _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: 20,
        ),
      ),
    );
  }
}
