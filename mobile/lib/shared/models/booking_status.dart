/// Status resmi booking sesuai `App\Enums\BookingStatus` di backend Laravel.
enum BookingStatus {
  pending('pending', 'Menunggu Diproses', false),
  contacted('contacted', 'Sudah Dihubungi', false),
  negotiation('negotiation', 'Konsultasi', false),
  waitingConfirmation('waiting_confirmation', 'Menunggu Konfirmasi', false),
  confirmed('confirmed', 'Dikonfirmasi', false),
  completed('completed', 'Selesai', true),
  cancelled('cancelled', 'Dibatalkan', true);

  const BookingStatus(this.apiValue, this.label, this.isTerminal);

  final String apiValue;
  final String label;
  final bool isTerminal;

  /// Daftar status tujuan yang diizinkan sesuai backend `BookingStatus::allowedTransitions()`.
  List<BookingStatus> get allowedTransitions {
    switch (this) {
      case BookingStatus.pending:
        return const <BookingStatus>[
          BookingStatus.contacted,
          BookingStatus.negotiation,
          BookingStatus.waitingConfirmation,
          BookingStatus.confirmed,
          BookingStatus.cancelled,
        ];
      case BookingStatus.contacted:
        return const <BookingStatus>[
          BookingStatus.negotiation,
          BookingStatus.waitingConfirmation,
          BookingStatus.confirmed,
          BookingStatus.cancelled,
        ];
      case BookingStatus.negotiation:
        return const <BookingStatus>[
          BookingStatus.waitingConfirmation,
          BookingStatus.confirmed,
          BookingStatus.cancelled,
        ];
      case BookingStatus.waitingConfirmation:
        return const <BookingStatus>[
          BookingStatus.confirmed,
          BookingStatus.cancelled,
        ];
      case BookingStatus.confirmed:
        return const <BookingStatus>[
          BookingStatus.completed,
          BookingStatus.cancelled,
        ];
      case BookingStatus.completed:
      case BookingStatus.cancelled:
        return const <BookingStatus>[];
    }
  }

  bool canTransitionTo(BookingStatus next) => allowedTransitions.contains(next);

  static BookingStatus fromApiValue(String? raw) {
    final normalized = raw?.trim().toLowerCase() ?? '';
    for (final status in BookingStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return BookingStatus.pending;
  }

  static BookingStatus? tryFromApiValue(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    final normalized = raw.trim().toLowerCase();
    for (final status in BookingStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return null;
  }
}
