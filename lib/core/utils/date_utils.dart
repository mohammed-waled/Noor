/// تواريخ نسبية عربية زي «منذ يومين».
String relativeArabicDate(DateTime date, {DateTime? now}) {
  final DateTime reference = now ?? DateTime.now();
  final int days = reference.difference(date).inDays;
  if (days <= 0) {
    final int hours = reference.difference(date).inHours;
    if (hours <= 0) {
      return 'الآن';
    }
    return hours == 1 ? 'منذ ساعة' : 'منذ $hours ساعة';
  }
  if (days == 1) {
    return 'منذ يوم';
  }
  if (days == 2) {
    return 'منذ يومين';
  }
  if (days <= 10) {
    return 'منذ $days أيام';
  }
  if (days < 30) {
    return 'منذ $days يوم';
  }
  final int months = days ~/ 30;
  return months == 1 ? 'منذ شهر' : 'منذ $months شهور';
}
