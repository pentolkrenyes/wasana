import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Menandai apakah pengguna tamu memasuki Beranda dari halaman Welcome atau Login,
/// sehingga tombol Kembali pada tab akar dapat mengembalikan pengguna ke `/welcome`.
class GuestWelcomeOriginNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void markFromWelcome() => state = true;

  void clear() => state = false;
}

final guestEnteredFromWelcomeProvider =
    NotifierProvider<GuestWelcomeOriginNotifier, bool>(
      GuestWelcomeOriginNotifier.new,
    );

/// Melakukan navigasi kembali yang aman: mem-pop stack bila masih ada rute
/// sebelumnya, atau mengarahkan ke [fallbackRoute] agar aplikasi tidak keluar.
void navigateBackOrFallback(
  BuildContext context, {
  required String fallbackRoute,
}) {
  final router = GoRouter.of(context);
  if (router.canPop()) {
    router.pop();
    return;
  }
  router.go(fallbackRoute);
}
