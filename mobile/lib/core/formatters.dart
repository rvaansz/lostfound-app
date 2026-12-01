import 'package:intl/intl.dart';

/// Contoh: 25 Nov 2026
String formatDate(DateTime date) =>
    DateFormat('d MMM yyyy', 'id_ID').format(date);

/// Contoh: 25 Nov 2026, 14:30
String formatDateTime(DateTime date) =>
    DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(date);

/// Format yang diterima API: 2026-11-25
String formatApiDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
