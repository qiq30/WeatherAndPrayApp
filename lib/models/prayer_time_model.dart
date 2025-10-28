// lib/models/prayer_time_model.dart

class PrayerTimes {
  final String imsak;
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;
  final String timezone; // <-- TAMBAHKAN INI

  PrayerTimes({
    required this.imsak,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.timezone, // <-- TAMBAHKAN INI
  });

  factory PrayerTimes.fromJson(Map<String, dynamic> json) {
    final timings = json['data']['timings'];
    final meta = json['data']['meta']; // <-- TAMBAHKAN INI
    return PrayerTimes(
      imsak: timings['Imsak'],
      fajr: timings['Fajr'],
      sunrise: timings['Sunrise'],
      dhuhr: timings['Dhuhr'],
      asr: timings['Asr'],
      maghrib: timings['Maghrib'],
      isha: timings['Isha'],
      timezone: meta['timezone'], // <-- TAMBAHKAN INI
    );
  }
}