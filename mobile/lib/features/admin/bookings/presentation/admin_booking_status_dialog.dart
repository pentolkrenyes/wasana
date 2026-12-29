import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/booking_model.dart';
import '../../../../shared/models/booking_status.dart';
import 'admin_booking_providers.dart';

/// Dialog perubahan status booking admin sesuai transisi yang diizinkan backend.
class AdminBookingStatusDialog extends ConsumerStatefulWidget {
  const AdminBookingStatusDialog({required this.booking, super.key});

  final BookingModel booking;

  @override
  ConsumerState<AdminBookingStatusDialog> createState() =>
      _AdminBookingStatusDialogState();
}

class _AdminBookingStatusDialogState
    extends ConsumerState<AdminBookingStatusDialog> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  late final TextEditingController _internalNoteController;

  BookingStatus? _selectedTarget;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<BookingStatus> get _allowedTargets =>
      widget.booking.status.allowedTransitions;

  @override
  void initState() {
    super.initState();
    _internalNoteController = TextEditingController(
      text: widget.booking.internalNote ?? '',
    );
    if (_allowedTargets.isNotEmpty) {
      _selectedTarget = _allowedTargets.first;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    _internalNoteController.dispose();
    super.dispose();
  }

  bool get _requiresCancelReason =>
      widget.booking.status == BookingStatus.confirmed &&
      _selectedTarget == BookingStatus.cancelled;

  Future<void> _submit() async {
    final target = _selectedTarget;
    if (target == null || _isSubmitting) {
      return;
    }

    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final updated = await performAdminBookingStatusUpdate(
        ref,
        bookingId: widget.booking.id,
        targetStatus: target,
        note: _noteController.text.trim(),
        includeInternalNote: true,
        internalNote: _internalNoteController.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).pop<BookingModel>(updated);
      }
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      String friendly = error.message;
      if (error.statusCode == 409) {
        friendly =
            'Tanggal acara sudah digunakan oleh booking lain. '
            'Silakan periksa kalender pemesanan.';
      } else if (error.statusCode == 403) {
        friendly =
            'Akses ditolak. Hanya admin yang dapat mengubah status booking.';
      }
      setState(() {
        _errorMessage = friendly;
        _isSubmitting = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage =
              'Gagal memperbarui status booking. Silakan coba lagi.';
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allowed = _allowedTargets;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: WasanaRadii.cardRadius),
      title: Text('Ubah Status Booking', style: theme.textTheme.titleLarge),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text('Status Saat Ini', style: theme.textTheme.labelSmall),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: StatusBadge(
                    status: widget.booking.status,
                    customLabel: widget.booking.statusLabel,
                  ),
                ),
                const SizedBox(height: WasanaSpacing.md),
                if (allowed.isEmpty)
                  Text(
                    'Booking berada pada status terminal (${widget.booking.status.label}) dan tidak dapat diubah lagi.',
                    style: theme.textTheme.bodyMedium,
                  )
                else ...<Widget>[
                  Text(
                    'Status Tujuan (Sesuai Aturan Sistem)',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: WasanaSpacing.xs),
                  DropdownButtonFormField<BookingStatus>(
                    initialValue: _selectedTarget,
                    isExpanded: true,
                    items: allowed
                        .map(
                          (status) => DropdownMenuItem<BookingStatus>(
                            value: status,
                            child: Text(status.label),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: _isSubmitting
                        ? null
                        : (val) => setState(() => _selectedTarget = val),
                  ),
                  const SizedBox(height: WasanaSpacing.md),
                  AppTextField(
                    controller: _noteController,
                    label: _requiresCancelReason
                        ? 'Alasan Pembatalan (Wajib)'
                        : 'Catatan Perubahan Status (Opsional)',
                    hintText: _requiresCancelReason
                        ? 'Jelaskan alasan pembatalan booking terkonfirmasi'
                        : 'Contoh: Sudah dihubungi via WhatsApp',
                    maxLines: 3,
                    enabled: !_isSubmitting,
                    validator: (value) {
                      if (_requiresCancelReason &&
                          (value == null || value.trim().isEmpty)) {
                        return 'Alasan pembatalan wajib diisi untuk status Dikonfirmasi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: WasanaSpacing.md),
                  AppTextField(
                    controller: _internalNoteController,
                    label: 'Catatan Internal Admin (Privat)',
                    hintText: 'Tidak ditampilkan ke customer',
                    maxLines: 3,
                    enabled: !_isSubmitting,
                  ),
                ],
                if (_errorMessage != null) ...<Widget>[
                  const SizedBox(height: WasanaSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(WasanaSpacing.sm),
                    decoration: BoxDecoration(
                      color: WasanaColors.errorSoft,
                      borderRadius: WasanaRadii.inputRadius,
                      border: Border.all(
                        color: WasanaColors.error.withValues(alpha: 0.4),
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
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: OutlineButton(
                label: 'Batal',
                onPressed: _isSubmitting
                    ? null
                    : () => Navigator.of(context).pop(),
              ),
            ),
            if (allowed.isNotEmpty) ...<Widget>[
              const SizedBox(width: WasanaSpacing.sm),
              Expanded(
                child: PrimaryButton(
                  label: 'Konfirmasi',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
