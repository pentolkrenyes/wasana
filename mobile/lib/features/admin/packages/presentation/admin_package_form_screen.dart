import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/package_model.dart';
import '../data/package_image_picker_service.dart';
import 'admin_package_providers.dart';

class _EditableFeatureRow {
  _EditableFeatureRow({required this.keyId, required String initialText})
    : controller = TextEditingController(text: initialText);

  final int keyId;
  final TextEditingController controller;
}

/// Layar tambah/edit paket wedding admin (`POST` / `PATCH /api/v1/admin/packages`).
class AdminPackageFormScreen extends ConsumerStatefulWidget {
  const AdminPackageFormScreen({super.key, this.packageId});

  final String? packageId;

  bool get isEditMode => packageId != null && packageId!.trim().isNotEmpty;

  @override
  ConsumerState<AdminPackageFormScreen> createState() =>
      _AdminPackageFormScreenState();
}

class _AdminPackageFormScreenState
    extends ConsumerState<AdminPackageFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _crewCountController = TextEditingController();

  final List<_EditableFeatureRow> _featureRows = <_EditableFeatureRow>[];
  int _nextFeatureKey = 1;

  bool _initialized = false;
  bool _isActive = true;
  bool _isSaving = false;
  bool _isPickingImage = false;
  PackageModel? _existingPackage;
  PickedPackageImage? _pickedImage;

  String? _formError;
  String? _nameError;
  String? _descriptionError;
  String? _priceError;
  String? _crewCountError;
  String? _featuresError;
  String? _imageError;

  @override
  void initState() {
    super.initState();
    if (!widget.isEditMode) {
      _addFeatureRow();
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _crewCountController.dispose();
    for (final row in _featureRows) {
      row.controller.dispose();
    }
    super.dispose();
  }

  void _populateFromPackage(PackageModel pkg) {
    if (_initialized) {
      return;
    }
    _existingPackage = pkg;
    _nameController.text = pkg.name;
    _descriptionController.text = pkg.description ?? '';
    _priceController.text = pkg.price.toString();
    _crewCountController.text = pkg.crewCount.toString();
    _isActive = pkg.isActive;

    for (final row in _featureRows) {
      row.controller.dispose();
    }
    _featureRows.clear();

    if (pkg.features.isEmpty) {
      _addFeatureRow();
    } else {
      for (final feature in pkg.features) {
        _addFeatureRow(initialText: feature.featureName);
      }
    }
    _initialized = true;
  }

  void _addFeatureRow({String initialText = ''}) {
    _featureRows.add(
      _EditableFeatureRow(keyId: _nextFeatureKey++, initialText: initialText),
    );
  }

  void _removeFeatureAt(int index) {
    if (index < 0 || index >= _featureRows.length) {
      return;
    }
    setState(() {
      final removed = _featureRows.removeAt(index);
      removed.controller.dispose();
      _featuresError = null;
    });
  }

  void _reorderFeature(int oldIndex, int newIndex) {
    setState(() {
      if (oldIndex < 0 ||
          oldIndex >= _featureRows.length ||
          newIndex < 0 ||
          newIndex >= _featureRows.length) {
        return;
      }
      final moved = _featureRows.removeAt(oldIndex);
      _featureRows.insert(newIndex, moved);
    });
  }

  void _moveFeatureStep(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= _featureRows.length) {
      return;
    }
    setState(() {
      final item = _featureRows.removeAt(index);
      _featureRows.insert(target, item);
    });
  }

  Future<void> _pickImage() async {
    setState(() {
      _isPickingImage = true;
      _imageError = null;
    });

    try {
      final outcome = await ref
          .read(adminPackageImagePickerProvider)
          .pickAndValidateFromGallery();

      if (!mounted) {
        return;
      }

      if (outcome.cancelled) {
        return;
      }

      if (outcome.errorMessage != null) {
        setState(() {
          _imageError = outcome.errorMessage;
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(outcome.errorMessage!)));
        return;
      }

      if (outcome.image != null) {
        setState(() {
          _pickedImage = outcome.image;
          _imageError = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _imageError = 'Gagal memilih foto dari galeri perangkat.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  String _formatBytes(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / 1024).ceil()} KB';
  }

  Future<void> _submit() async {
    setState(() {
      _formError = null;
      _nameError = null;
      _descriptionError = null;
      _priceError = null;
      _crewCountError = null;
      _featuresError = null;
      _imageError = null;
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    final cleanedFeatures = _featureRows
        .map((row) => row.controller.text.trim())
        .where((text) => text.isNotEmpty)
        .toList(growable: false);

    if (cleanedFeatures.isEmpty) {
      setState(() {
        _featuresError = 'Minimal 1 fasilitas paket harus diisi.';
      });
    }

    if (!formValid || cleanedFeatures.isEmpty) {
      return;
    }

    final parsedPrice = int.tryParse(_priceController.text.trim()) ?? 0;
    final parsedCrew = int.tryParse(_crewCountController.text.trim()) ?? 0;

    setState(() => _isSaving = true);
    try {
      if (widget.isEditMode) {
        final parsedId = int.parse(widget.packageId!);
        await performAdminUpdatePackage(
          ref,
          id: parsedId,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          price: parsedPrice,
          crewCount: parsedCrew,
          isActive: _isActive,
          features: cleanedFeatures,
          image: _pickedImage,
        );
      } else {
        await performAdminCreatePackage(
          ref,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          price: parsedPrice,
          crewCount: parsedCrew,
          isActive: _isActive,
          features: cleanedFeatures,
          image: _pickedImage,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditMode
                  ? 'Paket berhasil diperbarui.'
                  : 'Paket baru berhasil ditambahkan.',
            ),
          ),
        );
        context.pop();
      }
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }

      String? firstFieldError(List<String> keys) {
        for (final key in keys) {
          final value = error.firstFieldError(key);
          if (value != null && value.trim().isNotEmpty) {
            return value;
          }
        }
        return null;
      }

      String? firstNestedFeatureError() {
        for (final entry in error.fieldErrors.entries) {
          if (entry.key == 'features' || entry.key.startsWith('features.')) {
            if (entry.value.isNotEmpty) {
              return entry.value.first;
            }
          }
        }
        return null;
      }

      setState(() {
        _nameError = firstFieldError(const <String>['name']);
        _descriptionError = firstFieldError(const <String>['description']);
        _priceError = firstFieldError(const <String>['price']);
        _crewCountError = firstFieldError(const <String>['crew_count']);
        _featuresError = firstNestedFeatureError();
        _imageError = firstFieldError(const <String>['image']);
        _formError = error.statusCode == 403
            ? 'Akses ditolak. Hanya admin yang dapat menyimpan paket.'
            : error.message;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _formError = 'Gagal menyimpan data paket. Silakan coba lagi.';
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
    if (widget.isEditMode) {
      final parsedId = int.tryParse(widget.packageId!);
      if (parsedId == null || parsedId <= 0) {
        return Scaffold(
          appBar: AppBar(title: const Text('Edit Paket')),
          body: const SafeArea(
            child: EmptyState(
              icon: Icons.diamond_outlined,
              title: 'Paket Tidak Ditemukan',
              message: 'ID paket tidak valid.',
            ),
          ),
        );
      }

      final detailAsync = ref.watch(adminPackageDetailProvider(parsedId));
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Paket')),
        body: SafeArea(
          child: detailAsync.when(
            loading: () => const LoadingWidget(message: 'Memuat data paket...'),
            error: (error, _) => ErrorState(
              message: error is ApiException
                  ? error.message
                  : 'Gagal memuat data paket.',
              onRetry: () =>
                  ref.invalidate(adminPackageDetailProvider(parsedId)),
            ),
            data: (pkg) {
              _populateFromPackage(pkg);
              return _buildFormBody(context);
            },
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Paket Baru')),
      body: SafeArea(child: _buildFormBody(context)),
    );
  }

  Widget _buildFormBody(BuildContext context) {
    final theme = Theme.of(context);
    final rawPrice = int.tryParse(_priceController.text.trim()) ?? 0;
    final hasExistingServerImage =
        _existingPackage?.imageUrl != null &&
        _existingPackage!.imageUrl!.trim().isNotEmpty &&
        !_existingPackage!.isPlaceholderImage;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(WasanaSpacing.md),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (_formError != null) ...<Widget>[
              _PackageFormAlert(message: _formError!),
              const SizedBox(height: WasanaSpacing.md),
            ],
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionHeader(
                    title: 'Informasi Utama Paket',
                    subtitle: 'Harga dikirim dalam bilangan bulat Rupiah penuh',
                  ),
                  const SizedBox(height: WasanaSpacing.md),
                  AppTextField(
                    controller: _nameController,
                    label: 'Nama Paket',
                    hintText: 'Contoh: Paket Aruna',
                    errorText: _nameError,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    enabled: !_isSaving,
                    validator: (value) {
                      final trimmed = (value ?? '').trim();
                      if (trimmed.isEmpty) {
                        return 'Nama paket wajib diisi.';
                      }
                      if (trimmed.length < 2) {
                        return 'Nama paket minimal 2 karakter.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: WasanaSpacing.md),
                  AppTextField(
                    controller: _descriptionController,
                    label: 'Deskripsi Paket',
                    hintText:
                        'Jelaskan konsep dan cakupan layanan paket wedding...',
                    errorText: _descriptionError,
                    maxLines: 4,
                    maxLength: 3000,
                    textInputAction: TextInputAction.newline,
                    enabled: !_isSaving,
                    validator: (value) {
                      final trimmed = (value ?? '').trim();
                      if (trimmed.isEmpty) {
                        return 'Deskripsi paket wajib diisi.';
                      }
                      if (trimmed.length < 5) {
                        return 'Deskripsi minimal 5 karakter.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: WasanaSpacing.md),
                  AppTextField(
                    controller: _priceController,
                    label: 'Harga Paket (Rupiah)',
                    hintText: 'Contoh: 1500000',
                    helperText: rawPrice > 0
                        ? 'Tampilan harga: ${CurrencyFormatter.formatRupiah(rawPrice)}'
                        : 'Masukkan angka tanpa titik/koma, contoh 1500000',
                    errorText: _priceError,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    enabled: !_isSaving,
                    onChanged: (_) => setState(() {}),
                    validator: (value) {
                      final parsed = int.tryParse((value ?? '').trim());
                      if (parsed == null || parsed < 1) {
                        return 'Harga harus berupa angka positif minimal 1.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: WasanaSpacing.md),
                  AppTextField(
                    controller: _crewCountController,
                    label: 'Jumlah Crew',
                    hintText: 'Contoh: 4',
                    errorText: _crewCountError,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    enabled: !_isSaving,
                    validator: (value) {
                      final parsed = int.tryParse((value ?? '').trim());
                      if (parsed == null || parsed < 1) {
                        return 'Jumlah crew harus bilangan positif minimal 1.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: WasanaSpacing.sm),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Status Paket Aktif'),
                    subtitle: const Text(
                      'Paket aktif ditampilkan kepada customer untuk booking.',
                    ),
                    value: _isActive,
                    onChanged: _isSaving
                        ? null
                        : (val) => setState(() => _isActive = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: WasanaSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionHeader(
                    title: 'Foto Paket (Opsional)',
                    subtitle: 'Format JPEG, PNG, atau WebP • Maksimal 5 MB',
                  ),
                  const SizedBox(height: WasanaSpacing.sm),
                  ClipRRect(
                    borderRadius: WasanaRadii.cardRadius,
                    child: SizedBox(
                      height: 170,
                      width: double.infinity,
                      child: _pickedImage != null
                          ? Stack(
                              fit: StackFit.expand,
                              children: <Widget>[
                                Image.memory(
                                  _pickedImage!.bytes,
                                  fit: BoxFit.cover,
                                ),
                                Positioned(
                                  bottom: WasanaSpacing.xs,
                                  left: WasanaSpacing.xs,
                                  right: WasanaSpacing.xs,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: WasanaSpacing.xs,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: WasanaColors.primaryBlack
                                          .withValues(alpha: 0.78),
                                      borderRadius: WasanaRadii.badgeRadius,
                                    ),
                                    child: Text(
                                      'Preview baru: ${_pickedImage!.fileName} '
                                      '(${_formatBytes(_pickedImage!.sizeInBytes)})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color:
                                                WasanaColors.adminTextPrimary,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : hasExistingServerImage
                          ? Stack(
                              fit: StackFit.expand,
                              children: <Widget>[
                                Image.network(
                                  _existingPackage!.imageUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const _FormPhotoPlaceholder(),
                                ),
                                Positioned(
                                  bottom: WasanaSpacing.xs,
                                  left: WasanaSpacing.xs,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: WasanaSpacing.xs,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: WasanaColors.primaryBlack
                                          .withValues(alpha: 0.78),
                                      borderRadius: WasanaRadii.badgeRadius,
                                    ),
                                    child: Text(
                                      'Foto Saat Ini',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color:
                                                WasanaColors.adminTextPrimary,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : const _FormPhotoPlaceholder(),
                    ),
                  ),
                  if (_imageError != null) ...<Widget>[
                    const SizedBox(height: WasanaSpacing.xs),
                    Text(
                      _imageError!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: WasanaSpacing.sm),
                  Wrap(
                    spacing: WasanaSpacing.xs,
                    runSpacing: WasanaSpacing.xs,
                    children: <Widget>[
                      OutlineButton(
                        label: _pickedImage != null || hasExistingServerImage
                            ? 'Ganti Foto Paket'
                            : 'Pilih Foto dari Galeri',
                        icon: Icons.photo_library_outlined,
                        isLoading: _isPickingImage,
                        fullWidth: false,
                        onPressed: (_isSaving || _isPickingImage)
                            ? null
                            : _pickImage,
                      ),
                      if (_pickedImage != null)
                        TextButton.icon(
                          onPressed: _isSaving
                              ? null
                              : () => setState(() {
                                  _pickedImage = null;
                                  _imageError = null;
                                }),
                          icon: const Icon(Icons.undo_rounded, size: 18),
                          label: const Text('Batal Pilih Foto'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: WasanaSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SectionHeader(
                    title: 'Daftar Fasilitas',
                    subtitle:
                        'Tambah, edit, hapus, atau atur urutan fasilitas paket',
                    actionLabel: '+ Tambah',
                    onAction: _isSaving
                        ? null
                        : () => setState(() {
                            _addFeatureRow();
                            _featuresError = null;
                          }),
                  ),
                  if (_featuresError != null) ...<Widget>[
                    const SizedBox(height: WasanaSpacing.xs),
                    Text(
                      _featuresError!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: WasanaSpacing.sm),
                  if (_featureRows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: WasanaSpacing.sm,
                      ),
                      child: Text(
                        'Belum ada fasilitas. Tekan Tambah Fasilitas di bawah.',
                        style: theme.textTheme.bodySmall,
                      ),
                    )
                  else
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: false,
                      itemCount: _featureRows.length,
                      onReorderItem: _reorderFeature,
                      itemBuilder: (context, index) {
                        final row = _featureRows[index];
                        return Padding(
                          key: ValueKey<int>(row.keyId),
                          padding: const EdgeInsets.only(
                            bottom: WasanaSpacing.sm,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              ReorderableDragStartListener(
                                index: index,
                                child: const Padding(
                                  padding: EdgeInsets.only(
                                    top: 12,
                                    right: WasanaSpacing.xs,
                                  ),
                                  child: Icon(
                                    Icons.drag_indicator_rounded,
                                    size: 20,
                                    color: WasanaColors.champagneGold,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: AppTextField(
                                  controller: row.controller,
                                  hintText: 'Fasilitas ${index + 1}',
                                  enabled: !_isSaving,
                                  validator: (val) {
                                    final text = (val ?? '').trim();
                                    if (text.isEmpty) {
                                      return 'Isi fasilitas atau hapus baris ini.';
                                    }
                                    if (text.length < 2) {
                                      return 'Fasilitas minimal 2 karakter.';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  if (index > 0)
                                    IconButton(
                                      tooltip: 'Naikkan Urutan ${index + 1}',
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.arrow_upward_rounded,
                                        size: 18,
                                      ),
                                      onPressed: _isSaving
                                          ? null
                                          : () => _moveFeatureStep(index, -1),
                                    ),
                                  if (index < _featureRows.length - 1)
                                    IconButton(
                                      tooltip: 'Turunkan Urutan ${index + 1}',
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.arrow_downward_rounded,
                                        size: 18,
                                      ),
                                      onPressed: _isSaving
                                          ? null
                                          : () => _moveFeatureStep(index, 1),
                                    ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: IconButton(
                                  tooltip: 'Hapus Fasilitas ${index + 1}',
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: theme.colorScheme.error,
                                  ),
                                  onPressed: _isSaving
                                      ? null
                                      : () => _removeFeatureAt(index),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: WasanaSpacing.xs),
                  OutlineButton(
                    label: 'Tambah Fasilitas',
                    icon: Icons.add_circle_outline_rounded,
                    fullWidth: false,
                    onPressed: _isSaving
                        ? null
                        : () => setState(() {
                            _addFeatureRow();
                            _featuresError = null;
                          }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: WasanaSpacing.lg),
            PrimaryButton(
              label: _isSaving && _pickedImage != null
                  ? 'Mengunggah Foto & Menyimpan...'
                  : widget.isEditMode
                  ? 'Simpan Perubahan Paket'
                  : 'Simpan Paket Baru',
              icon: Icons.save_outlined,
              isLoading: _isSaving,
              onPressed: _isSaving ? null : _submit,
            ),
            const SizedBox(height: WasanaSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _FormPhotoPlaceholder extends StatelessWidget {
  const _FormPhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: WasanaColors.adminSurfaceElevated),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.add_photo_alternate_outlined,
              size: 36,
              color: WasanaColors.champagneGold,
            ),
            const SizedBox(height: 6),
            Text(
              'Belum ada foto paket terpilih',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _PackageFormAlert extends StatelessWidget {
  const _PackageFormAlert({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(WasanaSpacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withValues(alpha: 0.14),
        borderRadius: WasanaRadii.cardRadius,
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: theme.colorScheme.error,
          ),
          const SizedBox(width: WasanaSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
