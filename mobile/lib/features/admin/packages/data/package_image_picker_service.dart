import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// File gambar paket terpilih dari galeri perangkat sebelum diupload ke API.
class PickedPackageImage {
  const PickedPackageImage({
    required this.bytes,
    required this.fileName,
    required this.subtype,
    this.mimeType,
  });

  final Uint8List bytes;
  final String fileName;
  final String subtype;
  final String? mimeType;

  int get sizeInBytes => bytes.length;
}

class PackageImageValidationResult {
  const PackageImageValidationResult({
    required this.isValid,
    this.errorMessage,
    this.subtype,
  });

  final bool isValid;
  final String? errorMessage;
  final String? subtype;
}

/// Validator format (`JPEG`, `PNG`, `WebP`) & batas ukuran (`5 MB`) gambar paket.
class PackageImageValidator {
  const PackageImageValidator._();

  static const int maxFileSizeBytes = 5 * 1024 * 1024;

  static const Map<String, String> _allowedMimeToSubtype = <String, String>{
    'image/jpeg': 'jpeg',
    'image/jpg': 'jpeg',
    'image/png': 'png',
    'image/webp': 'webp',
  };

  static const Map<String, String> _allowedExtToSubtype = <String, String>{
    'jpg': 'jpeg',
    'jpeg': 'jpeg',
    'png': 'png',
    'webp': 'webp',
  };

  static PackageImageValidationResult validate({
    required String fileName,
    required int byteLength,
    String? mimeType,
  }) {
    if (byteLength <= 0) {
      return const PackageImageValidationResult(
        isValid: false,
        errorMessage: 'File gambar kosong atau tidak dapat dibaca.',
      );
    }

    if (byteLength > maxFileSizeBytes) {
      return const PackageImageValidationResult(
        isValid: false,
        errorMessage: 'Ukuran gambar maksimal 5 MB.',
      );
    }

    String? resolvedSubtype;

    if (mimeType != null && mimeType.trim().isNotEmpty) {
      final normalizedMime = mimeType.trim().toLowerCase();
      resolvedSubtype = _allowedMimeToSubtype[normalizedMime];
      if (resolvedSubtype == null) {
        return const PackageImageValidationResult(
          isValid: false,
          errorMessage: 'Format gambar harus JPEG, PNG, atau WebP.',
        );
      }
    }

    final cleanName = fileName.trim().toLowerCase();
    final dotIndex = cleanName.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < cleanName.length - 1) {
      final ext = cleanName.substring(dotIndex + 1);
      final extSubtype = _allowedExtToSubtype[ext];
      if (extSubtype == null) {
        return const PackageImageValidationResult(
          isValid: false,
          errorMessage: 'Format gambar harus JPEG, PNG, atau WebP.',
        );
      }
      resolvedSubtype ??= extSubtype;
    }

    if (resolvedSubtype == null) {
      return const PackageImageValidationResult(
        isValid: false,
        errorMessage: 'Format gambar harus JPEG, PNG, atau WebP.',
      );
    }

    return PackageImageValidationResult(
      isValid: true,
      subtype: resolvedSubtype,
    );
  }
}

/// Hasil pemilihan foto dari perangkat (dapat berupa foto valid atau error validasi).
class PickImageOutcome {
  const PickImageOutcome({this.image, this.errorMessage});

  final PickedPackageImage? image;
  final String? errorMessage;

  bool get cancelled => image == null && errorMessage == null;
}

/// Pembungkus [ImagePicker] agar dapat di-mock bersih di unit/widget test.
class AdminImagePickerService {
  AdminImagePickerService({Future<XFile?> Function()? galleryPicker})
    : _galleryPicker = galleryPicker ?? _defaultPicker;

  final Future<XFile?> Function() _galleryPicker;

  static Future<XFile?> _defaultPicker() {
    return ImagePicker().pickImage(source: ImageSource.gallery);
  }

  Future<PickImageOutcome> pickAndValidateFromGallery() async {
    final file = await _galleryPicker();
    if (file == null) {
      return const PickImageOutcome();
    }

    final bytes = await file.readAsBytes();
    final fileName = file.name.trim().isNotEmpty
        ? file.name.trim()
        : 'image.jpg';
    final validation = PackageImageValidator.validate(
      fileName: fileName,
      byteLength: bytes.length,
      mimeType: file.mimeType,
    );

    if (!validation.isValid) {
      return PickImageOutcome(errorMessage: validation.errorMessage);
    }

    return PickImageOutcome(
      image: PickedPackageImage(
        bytes: bytes,
        fileName: fileName,
        subtype: validation.subtype ?? 'jpeg',
        mimeType: file.mimeType,
      ),
    );
  }
}
