import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_session_provider.dart';
import '../data/app_update_remote_data_source.dart';
import '../data/app_update_repository.dart';
import '../domain/app_update_info.dart';

/// Mengecek apakah aplikasi berjalan pada `AutomatedTestWidgetsFlutterBinding`
/// agar widget test lama tidak memicu network timer yang tidak diharapkan.
bool isAutomatedWidgetTestEnvironment() {
  try {
    return WidgetsBinding.instance.runtimeType.toString().contains(
      'AutomatedTestWidgetsFlutterBinding',
    );
  } catch (_) {
    return false;
  }
}

class AppUpdateState {
  const AppUpdateState({
    this.isChecking = false,
    this.hasInitialized = false,
    this.hasAttemptedAutoCheck = false,
    this.installedApp,
    this.availableUpdate,
    this.isMandatory = false,
    this.lastCheckedAt,
    this.lastErrorMessage,
    this.dismissedVersionCodeForSession,
    this.dialogShownVersionCodeForSession,
  });

  final bool isChecking;
  final bool hasInitialized;
  final bool hasAttemptedAutoCheck;
  final InstalledAppInfo? installedApp;
  final AppUpdateInfo? availableUpdate;
  final bool isMandatory;
  final DateTime? lastCheckedAt;
  final String? lastErrorMessage;
  final int? dismissedVersionCodeForSession;
  final int? dialogShownVersionCodeForSession;

  bool get hasUpdate => availableUpdate != null;

  bool get shouldShowBanner =>
      availableUpdate != null &&
      (isMandatory ||
          dismissedVersionCodeForSession != availableUpdate!.versionCode);

  bool get shouldPresentAutoDialog =>
      availableUpdate != null &&
      (isMandatory ||
          (dismissedVersionCodeForSession != availableUpdate!.versionCode &&
              dialogShownVersionCodeForSession !=
                  availableUpdate!.versionCode));

  AppUpdateState copyWith({
    bool? isChecking,
    bool? hasInitialized,
    bool? hasAttemptedAutoCheck,
    InstalledAppInfo? installedApp,
    AppUpdateInfo? availableUpdate,
    bool clearAvailableUpdate = false,
    bool? isMandatory,
    DateTime? lastCheckedAt,
    String? lastErrorMessage,
    bool clearError = false,
    int? dismissedVersionCodeForSession,
    int? dialogShownVersionCodeForSession,
  }) {
    return AppUpdateState(
      isChecking: isChecking ?? this.isChecking,
      hasInitialized: hasInitialized ?? this.hasInitialized,
      hasAttemptedAutoCheck:
          hasAttemptedAutoCheck ?? this.hasAttemptedAutoCheck,
      installedApp: installedApp ?? this.installedApp,
      availableUpdate: clearAvailableUpdate
          ? null
          : (availableUpdate ?? this.availableUpdate),
      isMandatory: isMandatory ?? this.isMandatory,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      lastErrorMessage: clearError
          ? null
          : (lastErrorMessage ?? this.lastErrorMessage),
      dismissedVersionCodeForSession:
          dismissedVersionCodeForSession ?? this.dismissedVersionCodeForSession,
      dialogShownVersionCodeForSession:
          dialogShownVersionCodeForSession ??
          this.dialogShownVersionCodeForSession,
    );
  }
}

final appUpdateRemoteDataSourceProvider = Provider<AppUpdateRemoteDataSource>(
  (ref) => AppUpdateRemoteDataSource(),
);

final appUpdateAutoCheckEnabledProvider = Provider<bool>(
  (ref) => !isAutomatedWidgetTestEnvironment(),
);

final appUpdateRepositoryProvider = Provider<AppUpdateRepository>((ref) {
  return AppUpdateRepository(
    remoteDataSource: ref.watch(appUpdateRemoteDataSourceProvider),
    storageService: ref.watch(secureStorageServiceProvider),
  );
});

class AppUpdateNotifier extends Notifier<AppUpdateState> {
  @override
  AppUpdateState build() => const AppUpdateState();

  Future<void> ensureMetadataLoaded() async {
    if (state.hasInitialized && state.installedApp != null) {
      return;
    }
    final repository = ref.read(appUpdateRepositoryProvider);
    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      repository.getInstalledAppInfo(),
      repository.getLastCheckedAt(),
    ]);
    if (!ref.mounted) {
      return;
    }
    state = state.copyWith(
      hasInitialized: true,
      installedApp: results[0] as InstalledAppInfo,
      lastCheckedAt: results[1] as DateTime?,
    );
  }

  Future<void> checkAutomaticallyOnce() async {
    if (!ref.read(appUpdateAutoCheckEnabledProvider)) {
      await ensureMetadataLoaded();
      return;
    }
    if (state.hasAttemptedAutoCheck || state.isChecking) {
      return;
    }

    state = state.copyWith(hasAttemptedAutoCheck: true);
    await _runCheck(isManual: false);
  }

  Future<AppUpdateCheckResult> checkManually() {
    return _runCheck(isManual: true);
  }

  Future<AppUpdateCheckResult> _runCheck({required bool isManual}) async {
    final repository = ref.read(appUpdateRepositoryProvider);
    state = state.copyWith(isChecking: true, clearError: isManual);

    final result = await repository.checkForUpdates();
    if (!ref.mounted) {
      return result;
    }

    if (result.hasError) {
      state = state.copyWith(
        isChecking: false,
        hasInitialized: true,
        installedApp: result.installedApp,
        lastErrorMessage: isManual ? result.errorMessage : null,
      );
      return result;
    }

    state = state.copyWith(
      isChecking: false,
      hasInitialized: true,
      installedApp: result.installedApp,
      lastCheckedAt: result.checkedAt,
      availableUpdate: result.availableUpdate,
      clearAvailableUpdate: result.availableUpdate == null,
      isMandatory: result.isMandatory,
      clearError: true,
    );
    return result;
  }

  void markDialogShown(int versionCode) {
    if (state.dialogShownVersionCodeForSession == versionCode) {
      return;
    }
    state = state.copyWith(dialogShownVersionCodeForSession: versionCode);
  }

  void dismissForSession(int versionCode) {
    state = state.copyWith(
      dismissedVersionCodeForSession: versionCode,
      dialogShownVersionCodeForSession: versionCode,
    );
  }

  Future<bool> launchApkDownload(AppUpdateInfo update) {
    return ref.read(appUpdateRepositoryProvider).openApkDownload(update);
  }

  Future<bool> launchReleasePage([String? url]) {
    return ref.read(appUpdateRepositoryProvider).openReleasePage(url);
  }
}

final appUpdateProvider = NotifierProvider<AppUpdateNotifier, AppUpdateState>(
  AppUpdateNotifier.new,
);
