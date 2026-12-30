import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/app_update_info.dart';
import '../app_update_providers.dart';
import 'update_available_dialog.dart';

/// Pembungkus layar pasca-Splash (`WelcomeScreen`, `CustomerShell`, `AdminShell`)
/// untuk memicu pengecekan pembaruan otomatis sekali per sesi dan menampilkan
/// dialog non-paksa saat versi Direct APK yang lebih baru tersedia.
class AppUpdateListener extends ConsumerStatefulWidget {
  const AppUpdateListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppUpdateListener> createState() => _AppUpdateListenerState();
}

class _AppUpdateListenerState extends ConsumerState<AppUpdateListener> {
  bool _isDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }
      await ref.read(appUpdateProvider.notifier).checkAutomaticallyOnce();
      if (mounted) {
        _presentDialogIfNeeded(ref.read(appUpdateProvider));
      }
    });
  }

  Future<void> _presentDialogIfNeeded(AppUpdateState state) async {
    if (_isDialogOpen || !mounted || !state.shouldPresentAutoDialog) {
      return;
    }
    final update = state.availableUpdate;
    if (update == null) {
      return;
    }

    _isDialogOpen = true;
    ref.read(appUpdateProvider.notifier).markDialogShown(update.versionCode);

    try {
      await showUpdateAvailableDialog(
        context: context,
        update: update,
        isMandatory: state.isMandatory,
        onDownload: () => _launchDownload(update),
        onOpenReleasePage: () => _launchReleasePage(update),
        onLater: () => ref
            .read(appUpdateProvider.notifier)
            .dismissForSession(update.versionCode),
      );
    } finally {
      _isDialogOpen = false;
    }
  }

  Future<void> _launchDownload(AppUpdateInfo update) async {
    final launched = await ref
        .read(appUpdateProvider.notifier)
        .launchApkDownload(update);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak dapat membuka browser untuk mengunduh APK pembaruan.',
          ),
        ),
      );
    }
  }

  Future<void> _launchReleasePage(AppUpdateInfo update) async {
    final launched = await ref
        .read(appUpdateProvider.notifier)
        .launchReleasePage(update.releasePageUrl);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka halaman unduh resmi WASANA.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AppUpdateState>(appUpdateProvider, (previous, next) {
      if (next.shouldPresentAutoDialog) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _presentDialogIfNeeded(next);
        });
      }
    });

    return widget.child;
  }
}
