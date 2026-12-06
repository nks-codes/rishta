/// Safe date string formatting helpers for classified ad timestamps.
class DateFormatter {
  DateFormatter._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Attempts to parse common PHP/ISO date strings and returns e.g. "02 Dec 2026".
  /// Falls back cleanly to the raw trimmed string if unparseable.
  static String formatShortDate(String? raw) {
    if (raw == null) return '';
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';

    final normalized = trimmed.contains(' ') && !trimmed.contains('T')
        ? trimmed.replaceFirst(' ', 'T')
        : trimmed;

    final parsed = DateTime.tryParse(normalized);
    if (parsed == null) {
      return trimmed;
    }

    final day = parsed.day.toString().padLeft(2, '0');
    final month = _months[parsed.month - 1];
    return '$day $month ${parsed.year}';
  }
}
