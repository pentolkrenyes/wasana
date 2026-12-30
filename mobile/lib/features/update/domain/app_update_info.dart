import 'dart:convert';

import '../../../core/config/app_config.dart';
import '../../../core/constants/app_constants.dart';

/// Exception terstruktur ketika manifest `version.json` tidak valid atau tidak tepercaya.
class AppUpdateManifestException implements Exception {
  const AppUpdateManifestException(this.message);

  final String message;

  @override
  String toString() => 'AppUpdateManifestException: $message';
}

/// Informasi aplikasi WASANA yang sedang terpasang di perangkat pengguna.
class InstalledAppInfo {
  const InstalledAppInfo({
    required this.packageName,
    required this.versionName,
    required this.versionCode,
  });

  final String packageName;
  final String versionName;
  final int versionCode;

  String get formattedVersion => '$versionName (Build $versionCode)';
}

/// Metadata rilis Direct APK dari manifest `version.json` resmi WASANA.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.schemaVersion,
    required this.appName,
    required this.platform,
    required this.packageName,
    required this.versionName,
    required this.versionCode,
    required this.minimumSupportedVersionCode,
    required this.mandatoryUpdate,
    required this.apkUrl,
    required this.releasePageUrl,
    required this.sha256,
    required this.sizeBytes,
    required this.releasedAt,
    required this.releaseNotes,
  });

  final int schemaVersion;
  final String appName;
  final String platform;
  final String packageName;
  final String versionName;
  final int versionCode;
  final int minimumSupportedVersionCode;
  final bool mandatoryUpdate;
  final String apkUrl;
  final String releasePageUrl;
  final String sha256;
  final int sizeBytes;
  final DateTime releasedAt;
  final List<String> releaseNotes;

  Uri get apkUri => Uri.parse(apkUrl);
  Uri get releasePageUri => Uri.parse(releasePageUrl);

  String get formattedSize {
    if (sizeBytes < 1024 * 1024) {
      final kb = (sizeBytes / 1024).round();
      return '$kb KB';
    }
    final mb = (sizeBytes / (1024 * 1024)).toStringAsFixed(1);
    return '${mb.replaceAll('.', ',')} MB';
  }

  String get shortSha256 =>
      sha256.length >= 16 ? '${sha256.substring(0, 16)}…' : sha256;

  bool isNewerThan(InstalledAppInfo installed) =>
      versionCode > installed.versionCode;

  bool isMandatoryFor(InstalledAppInfo installed) =>
      isNewerThan(installed) &&
      (mandatoryUpdate || installed.versionCode < minimumSupportedVersionCode);

  factory AppUpdateInfo.fromJson(dynamic raw) =>
      AppUpdateManifestValidator.parseAndValidate(raw);
}

/// Validator ketat manifest `version.json` agar APK dari sumber tidak sah ditolak.
class AppUpdateManifestValidator {
  const AppUpdateManifestValidator._();

  static const int supportedSchemaVersion = 1;
  static const int maxApkSizeBytes = 500 * 1024 * 1024;
  static final RegExp _semverPattern = RegExp(
    r'^\d+\.\d+\.\d+(?:[-+][A-Za-z0-9.+-]+)?$',
  );
  static final RegExp _sha256Pattern = RegExp(r'^[a-fA-F0-9]{64}$');

  static AppUpdateInfo parseAndValidate(dynamic raw) {
    final Map<String, dynamic> map = _decodeToMap(raw);

    final schemaVersion = _requireInt(map, 'schema_version');
    if (schemaVersion != supportedSchemaVersion) {
      throw AppUpdateManifestException(
        'schema_version tidak didukung: $schemaVersion',
      );
    }

    final appName = _requireNonEmptyString(map, 'app_name');
    if (appName != AppConstants.appName) {
      throw AppUpdateManifestException('app_name tidak cocok: $appName');
    }

    final platform = _requireNonEmptyString(map, 'platform').toLowerCase();
    if (platform != 'android') {
      throw AppUpdateManifestException('platform tidak didukung: $platform');
    }

    final packageName = _requireNonEmptyString(map, 'package_name');
    if (packageName != AppConstants.expectedAndroidPackageName) {
      throw AppUpdateManifestException(
        'package_name tidak cocok: $packageName',
      );
    }

    final versionName = _requireNonEmptyString(map, 'version_name');
    if (!_semverPattern.hasMatch(versionName)) {
      throw AppUpdateManifestException(
        'Format version_name tidak valid: $versionName',
      );
    }

    final versionCode = _requireInt(map, 'version_code');
    if (versionCode <= 0) {
      throw AppUpdateManifestException(
        'version_code harus bernilai positif: $versionCode',
      );
    }

    final minimumSupported = _requireInt(map, 'minimum_supported_version_code');
    if (minimumSupported < 1 || minimumSupported > versionCode) {
      throw AppUpdateManifestException(
        'minimum_supported_version_code tidak valid: $minimumSupported',
      );
    }

    final mandatoryUpdate = _requireBool(map, 'mandatory_update');

    final apkUrl = _requireNonEmptyString(map, 'apk_url');
    final apkUri = Uri.tryParse(apkUrl);
    if (!AppConfig.isTrustedOfficialUpdateUri(apkUri, requireApkExt: true)) {
      throw AppUpdateManifestException(
        'apk_url wajib HTTPS dari domain resmi wasana.web.id dan berakhiran .apk.',
      );
    }

    final releasePageUrl = _requireNonEmptyString(map, 'release_page_url');
    final releasePageUri = Uri.tryParse(releasePageUrl);
    if (!AppConfig.isTrustedOfficialUpdateUri(releasePageUri)) {
      throw AppUpdateManifestException(
        'release_page_url wajib HTTPS dari domain resmi wasana.web.id.',
      );
    }

    final sha256Raw = _requireNonEmptyString(map, 'sha256');
    if (!_sha256Pattern.hasMatch(sha256Raw)) {
      throw const AppUpdateManifestException(
        'Checksum sha256 wajib 64 karakter heksadesimal.',
      );
    }

    final sizeBytes = _requireInt(map, 'size_bytes');
    if (sizeBytes <= 0 || sizeBytes > maxApkSizeBytes) {
      throw AppUpdateManifestException('size_bytes tidak wajar: $sizeBytes');
    }

    final releasedAtRaw = _requireNonEmptyString(map, 'released_at');
    final releasedAt = DateTime.tryParse(releasedAtRaw);
    if (releasedAt == null) {
      throw AppUpdateManifestException(
        'Format tanggal released_at tidak valid: $releasedAtRaw',
      );
    }

    final notesRaw = map['release_notes'];
    if (notesRaw is! List || notesRaw.isEmpty) {
      throw const AppUpdateManifestException(
        'release_notes wajib berisi minimal satu catatan pembaruan.',
      );
    }
    final releaseNotes = <String>[];
    for (final item in notesRaw) {
      if (item is! String || item.trim().isEmpty) {
        throw const AppUpdateManifestException(
          'Setiap item release_notes wajib berupa teks non-kosong.',
        );
      }
      releaseNotes.add(item.trim());
    }

    return AppUpdateInfo(
      schemaVersion: schemaVersion,
      appName: appName,
      platform: platform,
      packageName: packageName,
      versionName: versionName,
      versionCode: versionCode,
      minimumSupportedVersionCode: minimumSupported,
      mandatoryUpdate: mandatoryUpdate,
      apkUrl: apkUrl,
      releasePageUrl: releasePageUrl,
      sha256: sha256Raw.toLowerCase(),
      sizeBytes: sizeBytes,
      releasedAt: releasedAt,
      releaseNotes: List<String>.unmodifiable(releaseNotes),
    );
  }

  static Map<String, dynamic> _decodeToMap(dynamic raw) {
    dynamic candidate = raw;
    if (raw is String) {
      try {
        candidate = jsonDecode(raw);
      } catch (_) {
        throw const AppUpdateManifestException('Manifest bukan JSON valid.');
      }
    }

    if (candidate is Map<String, dynamic>) {
      return candidate;
    }
    if (candidate is Map) {
      return Map<String, dynamic>.from(candidate);
    }
    throw const AppUpdateManifestException(
      'Struktur root manifest harus berupa JSON object.',
    );
  }

  static String _requireNonEmptyString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String || value.trim().isEmpty) {
      throw AppUpdateManifestException('Field $key wajib diisi.');
    }
    return value.trim();
  }

  static int _requireInt(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! int) {
      throw AppUpdateManifestException(
        'Field $key wajib berupa bilangan bulat.',
      );
    }
    return value;
  }

  static bool _requireBool(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! bool) {
      throw AppUpdateManifestException('Field $key wajib berupa boolean.');
    }
    return value;
  }
}
