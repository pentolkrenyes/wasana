import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/package_model.dart';
import '../../../auth/presentation/auth_session_provider.dart';
import '../../home/presentation/public_content_providers.dart';
import '../data/booking_remote_data_source.dart';
import 'booking_providers.dart';

/// Formulir pemesanan layanan WASANA untuk customer yang sudah login.
class CustomerBookingFormScreen extends ConsumerStatefulWidget {
  const CustomerBookingFormScreen({super.key, this.initialPackageId});

  final int? initialPackageId;

  @override
  ConsumerState<CustomerBookingFormScreen> createState() =>
      _CustomerBookingFormScreenState();
}

class _CustomerBookingFormScreenState
    extends ConsumerState<CustomerBookingFormScreen> {
  static const List<String> _eventTypes = <String>[
    'Akad Nikah',
    'Resepsi',
    'Akad & Resepsi',
    'Lamaran / Tunangan',
    'Pernikahan',
  ];

  final _formKey = GlobalKey<FormState>();
  final _brideNameController = TextEditingController();
  final _groomNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _venueController = TextEditingController();
  final _venueAddressController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedEventType = 'Akad & Resepsi';
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int? _selectedPackageId;
  bool _initializedPhone = false;
  String? _dateTimeValidationError;

  @override
  void initState() {
    super.initState();
    _selectedPackageId = widget.initialPackageId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedPhone) {
      final profilePhone = ref.read(authSessionProvider).user?.phone;
      if (profilePhone != null && profilePhone.trim().isNotEmpty) {
        _phoneController.text = profilePhone;
      }
      _initializedPhone = true;
    }
  }

  @override
  void dispose() {
    _brideNameController.dispose();
    _groomNameController.dispose();
    _phoneController.dispose();
    _venueController.dispose();
    _venueAddressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickEventDate() async {
    final todayJakarta = DateFormatter.todayInJakarta();
    final initial =
        _selectedDate != null && !_selectedDate!.isBefore(todayJakarta)
        ? _selectedDate!
        : todayJakarta.add(const Duration(days: 7));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: todayJakarta,
      lastDate: DateTime(todayJakarta.year + 5, 12, 31),
      helpText: 'Pilih Tanggal Acara',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
        _dateTimeValidationError = null;
      });
    }
  }

  Future<void> _pickEventTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 9, minute: 0),
      helpText: 'Pilih Jam Acara (WIB)',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedTime = picked;
        _dateTimeValidationError = null;
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _proceedToSummary(List<PackageModel> activePackages) {
    setState(() => _dateTimeValidationError = null);

    final isFormValid = _formKey.currentState!.validate();
    final todayJakarta = DateFormatter.todayInJakarta();

    if (_selectedDate == null) {
      setState(() {
        _dateTimeValidationError = 'Tanggal acara wajib dipilih.';
      });
      return;
    }

    if (_selectedDate!.isBefore(todayJakarta)) {
      setState(() {
        _dateTimeValidationError = 'Tanggal acara tidak boleh di masa lalu.';
      });
      return;
    }

    if (_selectedTime == null) {
      setState(() {
        _dateTimeValidationError = 'Jam acara wajib dipilih.';
      });
      return;
    }

    if (!isFormValid || activePackages.isEmpty) {
      return;
    }

    final chosenPackage = activePackages.firstWhere(
      (pkg) => pkg.id == _selectedPackageId,
      orElse: () => activePackages.first,
    );

    final draft = BookingDraft(
      packageItem: chosenPackage,
      brideName: _brideNameController.text.trim(),
      groomName: _groomNameController.text.trim(),
      phone: Validators.normalizePhone(_phoneController.text.trim()),
      eventType: _selectedEventType,
      eventDate: DateFormatter.toApiDate(_selectedDate!),
      eventTime: _formatTimeOfDay(_selectedTime!),
      venue: _venueController.text.trim(),
      venueAddress: _venueAddressController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    ref.read(bookingSubmissionProvider.notifier).prepareDraft(draft);
    context.push(AppRoutes.bookingSummary);
  }

  @override
  Widget build(BuildContext context) {
    final packagesAsync = ref.watch(packagesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Booking')),
      body: SafeArea(
        child: packagesAsync.when(
          loading: () =>
              const LoadingWidget(message: 'Memuat pilihan paket...'),
          error: (error, _) {
            final msg = error is ApiException
                ? error.message
                : 'Gagal memuat paket tersedia.';
            return ErrorState(
              message: msg,
              onRetry: () => ref.read(packagesProvider.notifier).refresh(),
            );
          },
          data: (packages) {
            if (packages.isEmpty) {
              return const EmptyState(
                icon: Icons.diamond_outlined,
                title: 'Paket Belum Tersedia',
                message: 'Saat ini tidak ada paket aktif yang dapat dibooking.',
              );
            }

            final selectedPackage = packages.firstWhere(
              (pkg) => pkg.id == _selectedPackageId,
              orElse: () => packages.first,
            );
            _selectedPackageId = selectedPackage.id;

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(WasanaSpacing.md),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: WasanaSpacing.maxContentWidth,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _FormSectionCard(
                          sectionBadge: 'A',
                          title: 'Informasi Pengantin',
                          children: <Widget>[
                            AppTextField(
                              controller: _brideNameController,
                              label: 'Nama Calon Pengantin Wanita',
                              hintText: 'Contoh: Aulia Rahma',
                              prefixIcon: Icons.person_outline_rounded,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              validator: (val) => Validators.requiredField(
                                val,
                                'Nama calon pengantin wanita',
                              ),
                            ),
                            const SizedBox(height: WasanaSpacing.md),
                            AppTextField(
                              controller: _groomNameController,
                              label: 'Nama Calon Pengantin Pria',
                              hintText: 'Contoh: Bima Pratama',
                              prefixIcon: Icons.person_outline_rounded,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              validator: (val) => Validators.requiredField(
                                val,
                                'Nama calon pengantin pria',
                              ),
                            ),
                            const SizedBox(height: WasanaSpacing.md),
                            AppTextField(
                              controller: _phoneController,
                              label: 'Nomor WhatsApp Konfirmasi',
                              hintText: '081234567890',
                              helperText: 'Diisi otomatis dari profil, silakan periksa atau perbarui jika perlu.',
                              prefixIcon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              validator: Validators.phoneNumber,
                            ),
                          ],
                        ),
                        const SizedBox(height: WasanaSpacing.md),
                        _FormSectionCard(
                          sectionBadge: 'B',
                          title: 'Informasi Acara',
                          children: <Widget>[
                            Text(
                              'Jenis Acara',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: WasanaSpacing.xs),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedEventType,
                              items: _eventTypes
                                  .map(
                                    (type) => DropdownMenuItem<String>(
                                      value: type,
                                      child: Text(type),
                                    ),
                                  )
                                  .toList(growable: false),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedEventType = value);
                                }
                              },
                              decoration: const InputDecoration(
                                prefixIcon: Icon(
                                  Icons.celebration_outlined,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: WasanaSpacing.md),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: _PickerFieldButton(
                                    label: 'Tanggal Acara',
                                    valueText: _selectedDate == null
                                        ? 'Pilih Tanggal'
                                        : DateFormatter.formatDate(
                                            _selectedDate!,
                                          ),
                                    icon: Icons.calendar_today_outlined,
                                    onTap: _pickEventDate,
                                  ),
                                ),
                                const SizedBox(width: WasanaSpacing.sm),
                                Expanded(
                                  child: _PickerFieldButton(
                                    label: 'Jam Acara (WIB)',
                                    valueText: _selectedTime == null
                                        ? 'Pilih Jam'
                                        : '${_formatTimeOfDay(_selectedTime!)} WIB',
                                    icon: Icons.schedule_outlined,
                                    onTap: _pickEventTime,
                                  ),
                                ),
                              ],
                            ),
                            if (_dateTimeValidationError != null) ...<Widget>[
                              const SizedBox(height: WasanaSpacing.xs),
                              Text(
                                _dateTimeValidationError!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: WasanaColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            const SizedBox(height: WasanaSpacing.md),
                            AppTextField(
                              controller: _venueController,
                              label: 'Nama Lokasi / Venue',
                              hintText: 'Contoh: Pendopo Agung Hotel',
                              prefixIcon: Icons.location_city_outlined,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              validator: (val) => Validators.requiredField(
                                val,
                                'Nama lokasi/venue',
                              ),
                            ),
                            const SizedBox(height: WasanaSpacing.md),
                            AppTextField(
                              controller: _venueAddressController,
                              label: 'Alamat Lengkap Lokasi',
                              hintText: 'Jalan, nomor, kecamatan, dan kota',
                              prefixIcon: Icons.location_on_outlined,
                              maxLines: 3,
                              textInputAction: TextInputAction.next,
                              validator: (val) {
                                final req = Validators.requiredField(
                                  val,
                                  'Alamat lengkap',
                                );
                                if (req != null) {
                                  return req;
                                }
                                if (val!.trim().length < 5) {
                                  return 'Alamat minimal 5 karakter';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: WasanaSpacing.md),
                        _FormSectionCard(
                          sectionBadge: 'C',
                          title: 'Paket Wedding',
                          children: <Widget>[
                            Text(
                              'Pilih Paket Layanan',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: WasanaSpacing.xs),
                            DropdownButtonFormField<int>(
                              initialValue: selectedPackage.id,
                              items: packages
                                  .map(
                                    (pkg) => DropdownMenuItem<int>(
                                      value: pkg.id,
                                      child: Text(
                                        '${pkg.name} — ${CurrencyFormatter.formatRupiah(pkg.price)}',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedPackageId = value);
                                }
                              },
                              decoration: const InputDecoration(
                                prefixIcon: Icon(
                                  Icons.diamond_outlined,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: WasanaSpacing.sm),
                            Container(
                              padding: const EdgeInsets.all(WasanaSpacing.sm),
                              decoration: BoxDecoration(
                                color: WasanaColors.champagneGoldSoft,
                                borderRadius: WasanaRadii.inputRadius,
                                border: Border.all(
                                  color: WasanaColors.champagneGold.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          '${selectedPackage.name} (${selectedPackage.crewCount} Crew)',
                                          style: theme.textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Harga terverifikasi sistem: '
                                          '${CurrencyFormatter.formatRupiah(selectedPackage.price)}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: WasanaColors.darkBrown,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: WasanaSpacing.md),
                        _FormSectionCard(
                          sectionBadge: 'D',
                          title: 'Catatan Tambahan',
                          children: <Widget>[
                            AppTextField(
                              controller: _notesController,
                              label: 'Catatan Kebutuhan (Opsional)',
                              hintText: 'Contoh: Nuansa akad pagi, permintaan khusus vendor, dll.',
                              maxLines: 4,
                              maxLength: 500,
                              textInputAction: TextInputAction.newline,
                            ),
                          ],
                        ),
                        const SizedBox(height: WasanaSpacing.lg),
                        PrimaryButton(
                          label: 'Tinjau Ringkasan Booking',
                          icon: Icons.fact_check_outlined,
                          onPressed: () => _proceedToSummary(packages),
                        ),
                        const SizedBox(height: WasanaSpacing.md),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.sectionBadge,
    required this.title,
    required this.children,
  });

  final String sectionBadge;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(WasanaSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 13,
                backgroundColor: WasanaColors.primaryBlack,
                child: Text(
                  sectionBadge,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: WasanaColors.champagneGold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: WasanaSpacing.xs),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: WasanaSpacing.md),
          ...children,
        ],
      ),
    );
  }
}

class _PickerFieldButton extends StatelessWidget {
  const _PickerFieldButton({
    required this.label,
    required this.valueText,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String valueText;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: WasanaSpacing.xs),
        InkWell(
          onTap: onTap,
          borderRadius: WasanaRadii.inputRadius,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: WasanaSpacing.sm,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: WasanaColors.whiteSurface,
              borderRadius: WasanaRadii.inputRadius,
              border: Border.all(color: WasanaColors.borderSubtle),
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, size: 18, color: WasanaColors.darkBrown),
                const SizedBox(width: WasanaSpacing.xs),
                Expanded(
                  child: Text(
                    valueText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
