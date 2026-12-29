import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_constants.dart';
import 'validators.dart';

/// Layanan pembuka tautan WhatsApp eksternal dengan pesan ter-URL-encode.
///
/// Sesuai MVP, pesan tidak pernah dikirim otomatis; pengguna membuka
/// aplikasi WhatsApp dan menekan kirim secara manual.
class WhatsAppLauncher {
  WhatsAppLauncher({Future<bool> Function(Uri uri)? urlLauncherFn})
    : _launch = urlLauncherFn ?? _defaultLaunch;

  final Future<bool> Function(Uri uri) _launch;

  static Future<bool> _defaultLaunch(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Membentuk URL `https://wa.me/<nomor>?text=<encoded>`.
  static Uri buildUri({
    required String rawPhoneNumber,
    required String message,
  }) {
    final normalized = Validators.normalizePhone(rawPhoneNumber);
    final safePhone = normalized.isNotEmpty
        ? normalized
        : AppConstants.whatsappNumber;
    final encodedText = Uri.encodeQueryComponent(message.trim());
    return Uri.parse('https://wa.me/$safePhone?text=$encodedText');
  }

  Future<bool> openChat({required String message, String? phoneNumber}) async {
    final target = (phoneNumber != null && phoneNumber.trim().isNotEmpty)
        ? phoneNumber
        : AppConstants.whatsappNumber;
    final uri = buildUri(rawPhoneNumber: target, message: message);
    return _launch(uri);
  }

  static String packageConsultationMessage(String packageName) {
    return 'Halo WASANA Wedding Organizer, saya ingin berkonsultasi mengenai $packageName.';
  }

  static String generalConsultationMessage() {
    return 'Halo WASANA Wedding Organizer, saya ingin berkonsultasi terkait rencana pernikahan kami.';
  }

  static String bookingCreatedMessage({
    required String bookingCode,
    required String packageName,
    required String eventDateLabel,
  }) {
    return 'Halo WASANA Wedding Organizer, saya baru saja mengirim booking '
        'dengan kode $bookingCode untuk $packageName (tanggal $eventDateLabel). '
        'Mohon arahan langkah selanjutnya.';
  }

  static String bookingStatusInquiryMessage({
    required String bookingCode,
    required String statusLabel,
  }) {
    return 'Halo WASANA Wedding Organizer, saya ingin menanyakan perkembangan '
        'booking $bookingCode (status saat ini: $statusLabel).';
  }

  static String adminContactCoupleMessage({
    required String coupleName,
    required String bookingCode,
  }) {
    return 'Halo $coupleName, kami dari tim admin WASANA Wedding Organizer '
        'ingin menindaklanjuti booking $bookingCode Anda.';
  }

  static String adminContactClientMessage(String clientName) {
    return 'Halo $clientName, kami dari tim admin WASANA Wedding Organizer '
        'menghubungi Anda terkait rencana acara pernikahan Anda.';
  }
}

final whatsappLauncherProvider = Provider<WhatsAppLauncher>(
  (ref) => WhatsAppLauncher(),
);
