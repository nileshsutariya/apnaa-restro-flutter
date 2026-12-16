import 'package:intl/intl.dart';

class DateHelper {
  DateHelper._();

  static String formatDateTime(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
  }

  static String formatTime(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    return DateFormat('hh:mm a').format(dt);
  }

  static String formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    return DateFormat('dd MMM yyyy').format(dt);
  }

  static String toApiDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  static String toApiDateTime(DateTime date) => DateFormat("yyyy-MM-dd'T'HH:mm").format(date);

  static String greetingForNow() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  static String todayFormatted() {
    return DateFormat('EEEE, d MMMM yyyy').format(DateTime.now());
  }
}
