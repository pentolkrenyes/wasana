import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_config.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../domain/app_update_info.dart';
import 'app_update_remote_data_source.dart';

/// Hasil pemeriksaan pembaruan aplikasi WASANA.
class AppUpdateCheckResult {
  const AppUpdateCheckResult({
    required this.installedApp,
    required this.checkedAt,
    this.availableUpdate,
    this.isMandatory = false,
    this.errorMessage,
  });

  final InstalledAppInfo installedApp;
  final DateTime checkedAt;
  final AppUpdateInfo? availableUpdate;
  final bool isMandatory;
  final String? errorMessage;

  bool get hasError => errorMessage != null && errorMessage!.isNotEmpty;
  bool get hasUpdate => !hasError && availableUpdate != null;
  bool get isUpToDate => !hasError && availableUpdate == null;
}

/// Repository pemeriksaan pembaruan Direct APK dan pembuka tautan unduh resmi.
class AppUpdateRepository {
  AppUpdateRepository({
    required this.remoteDataSource,
    required this.storageService,
    Future<InstalledAppInfo> Function()? installedAppReader,
    Future<bool> Function(Uri uri)? externalUrlLauncher,
    DateTime Function()? nowProvider,
  }) : _installedAppReader = installedAppReader ?? _readPlatformAppInfo,
       _externalUrlLauncher = externalUrlLauncher ?? _launchExternalUri,
       _now = nowProvider ?? DateTime.now;

  final AppUpdateRemoteDataSource remoteDataSource;
  final SecureStorageService storageService;
  final Future<InstalledAppInfo> Function() _installedAppReader;
  final Future<bool> Function(Uri uri) _externalUrlLauncher;
  final DateTime Function() _now;

  static Future<InstalledAppInfo> _readPlatformAppInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final parsedBuild = int.tryParse(info.buildNumber.trim());
      return InstalledAppInfo(
        packageName: info.packageName.trim().isNotEmpty
            ? info.packageName.trim()
            : AppConstants.expectedAndroidPackageName,
        versionName: info.version.trim().isNotEmpty
            ? info.version.trim()
            : '1.0.1',
        versionCode: (parsedBuild != null && parsedBuild > 0) ? parsedBuild : 2,
      );
    } on MissingPluginException {
      return const InstalledAppInfo(
        packageName: AppConstants.expectedAndroidPackageName,
        versionName: '1.0.1',
        versionCode: 2,
      );
    }
  }

  static Future<bool> _launchExternalUri(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<InstalledAppInfo> getInstalledAppInfo() => _installedAppReader();

  Future<DateTime?> getLastCheckedAt() =>
      storageService.readUpdateLastCheckedAt();

  Future<AppUpdateCheckResult> checkForUpdates() async {
    final installed = await _installedAppReader();
    final checkedAt = _now().toUtc();

    try {
      final latest = await remoteDataSource.fetchLatestManifest();
      await storageService.writeUpdateLastCheckedAt(checkedAt);

      if (latest.packageName != installed.packageName ||
          !latest.isNewerThan(installed)) {
        return AppUpdateCheckResult(
          installedApp: installed,
          checkedAt: checkedAt,
        );
      }

      return AppUpdateCheckResult(
        installedApp: installed,
        checkedAt: checkedAt,
        availableUpdate: latest,
        isMandatory: latest.isMandatoryFor(installed),
      );
    } on AppUpdateManifestException {
      return AppUpdateCheckResult(
        installedApp: installed,
        checkedAt: checkedAt,
        errorMessage:
            'Informasi pembaruan dari server resmi tidak valid saat ini.',
      );
    } on DioException catch (error) {
      final isTimeoutOrNetwork =
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionError;
      return AppUpdateCheckResult(
        installedApp: installed,
        checkedAt: checkedAt,
        errorMessage: isTimeoutOrNetwork
            ? 'Tidak dapat terhubung ke server pembaruan. Periksa koneksi internet Anda.'
            : 'Server pembaruan sedang tidak dapat diakses. Coba lagi nanti.',
      );
    } on TimeoutException {
      return AppUpdateCheckResult(
        installedApp: installed,
        checkedAt: checkedAt,
        errorMessage:
            'Pemeriksaan pembaruan melebihi batas waktu. Coba lagi nanti.',
      );
    } catch (_) {
      return AppUpdateCheckResult(
        installedApp: installed,
        checkedAt: checkedAt,
        errorMessage: 'Gagal memeriksa pembaruan aplikasi. Silakan coba lagi.',
      );
    }
  }

  Future<bool> openApkDownload(AppUpdateInfo update) async {
    final uri = update.apkUri;
    if (!AppConfig.isTrustedOfficialUpdateUri(uri, requireApkExt: true)) {
      return false;
    }
    return _externalUrlLauncher(uri);
  }

  Future<bool> openReleasePage([String? customUrl]) async {
    final uri = Uri.tryParse(customUrl ?? AppConstants.officialDownloadPageUrl);
    if (!AppConfig.isTrustedOfficialUpdateUri(uri)) {
      return false;
    }
    return _externalUrlLauncher(uri!);
  }
}
