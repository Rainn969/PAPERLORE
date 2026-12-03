class Formatters {
  static String currency(dynamic value) {
    final number = double.tryParse(
          value?.toString() ?? '',
        ) ??
        0;

    final formatted = number
        .round()
        .toString()
        .replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => '.',
        );

    return 'Rp $formatted';
  }
}