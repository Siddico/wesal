extension StringExtension on String {
  bool get isValidEmail {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    return emailRegex.hasMatch(this);
  }

  bool get isValidPhone {
    final phoneRegex = RegExp(r'^[+]?[0-9]{10,}$');
    return phoneRegex.hasMatch(this);
  }

  bool get isArabic {
    final arabicRegex = RegExp(r'[\u0600-\u06FF]');
    return arabicRegex.hasMatch(this);
  }

  String get capitalized {
    if (isEmpty) return '';
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  String get removeSpecialCharacters {
    return replaceAll(RegExp(r'[^\w\s]'), '');
  }
}

extension DoubleExtension on double {
  String toStringWithPrecision(int precision) {
    return toStringAsFixed(precision);
  }

  bool isWithinRange(double min, double max) {
    return this >= min && this <= max;
  }
}

extension IntExtension on int {
  bool get isPositive => this > 0;

  bool get isNegative => this < 0;

  bool get isZero => this == 0;

  Duration get seconds => Duration(seconds: this);

  Duration get milliseconds => Duration(milliseconds: this);

  Duration get minutes => Duration(minutes: this);
}

extension ListExtension<T> on List<T> {
  List<T> unique() {
    return toSet().toList();
  }

  T? getOrNull(int index) {
    if (index < 0 || index >= length) return null;
    return this[index];
  }
}

extension DateTimeExtension on DateTime {
  bool isToday() {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool isYesterday() {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  String timeAgo() {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inDays > 7) {
      return 'منذ أسبوع';
    } else if (difference.inDays >= 1) {
      return 'منذ ${difference.inDays} أيام';
    } else if (difference.inHours >= 1) {
      return 'منذ ${difference.inHours} ساعات';
    } else if (difference.inMinutes >= 1) {
      return 'منذ ${difference.inMinutes} دقائق';
    } else {
      return 'الآن';
    }
  }
}
