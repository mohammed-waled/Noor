/// وقت صلاة واحد.
class PrayerTime {
  const PrayerTime({required this.name, required this.time, required this.icon});

  final String name;
  final String time;
  final int icon;
}

/// مواقيت اليوم لمدينة معيّنة.
class PrayerTimes {
  const PrayerTimes({
    required this.city,
    required this.hijriDate,
    required this.times,
  });

  final String city;
  final String hijriDate;
  final List<PrayerTime> times;

  factory PrayerTimes.fromAladhan(
    Map<String, dynamic> data, {
    required String city,
  }) {
    final Object? timings = data['timings'];
    final Map<String, dynamic> map =
        timings is Map<String, dynamic> ? timings : const <String, dynamic>{};
    String read(String key) => (map[key] as String? ?? '').split(' ').first.trim();
    final List<PrayerTime> times = <PrayerTime>[
      PrayerTime(name: 'الفجر', time: read('Fajr'), icon: 0),
      PrayerTime(name: 'الشروق', time: read('Sunrise'), icon: 1),
      PrayerTime(name: 'الظهر', time: read('Dhuhr'), icon: 1),
      PrayerTime(name: 'العصر', time: read('Asr'), icon: 1),
      PrayerTime(name: 'المغرب', time: read('Maghrib'), icon: 2),
      PrayerTime(name: 'العشاء', time: read('Isha'), icon: 2),
    ].where((PrayerTime item) => item.time.isNotEmpty).toList(growable: false);

    final Object? date = data['date'];
    String hijri = '';
    if (date is Map<String, dynamic>) {
      final Object? hijriDate = date['hijri'];
      if (hijriDate is Map<String, dynamic>) {
        hijri = (hijriDate['date'] as String? ?? '').trim();
      }
    }

    return PrayerTimes(city: city, hijriDate: hijri, times: times);
  }
}
