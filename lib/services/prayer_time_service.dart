// lib/services/prayer_time_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/prayer_time_model.dart';

class PrayerTimeService {
  static const _baseUrl = 'https://api.aladhan.com/v1/timingsByCity';

  Future<PrayerTimes> getPrayerTimes(String city, String country) async {
    final response = await http.get(Uri.parse('$_baseUrl?city=$city&country=$country&method=2'));

    if (response.statusCode == 200) {
      return PrayerTimes.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load prayer times.');
    }
  }
}