// lib/providers/weather_provider.dart

import 'package:flutter/material.dart';
import '../models/prayer_time_model.dart';
import '../models/weather_forecast_model.dart';
import '../models/weather_model.dart';
import '../services/prayer_time_service.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  // Weather Data
  Weather? _weather;
  Weather? get weather => _weather;

  List<WeatherForecast> _hourlyForecast = [];
  List<WeatherForecast> get hourlyForecast => _hourlyForecast;

  List<WeatherForecast> _dailyForecast = [];
  List<WeatherForecast> get dailyForecast => _dailyForecast;

  // Prayer Time Data
  PrayerTimes? _prayerTimes;
  PrayerTimes? get prayerTimes => _prayerTimes;

  // State Management
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // *** NEW: Flag to track if the data is for the user's current GPS location ***
  bool _isCurrentUserLocation = false;
  bool get isCurrentUserLocation => _isCurrentUserLocation;

  // Services
  final WeatherService _weatherService = WeatherService('a64bc0d6900b4adf682614f2fb3a280c'); // <-- GANTI DENGAN API KEY ANDA
  final PrayerTimeService _prayerTimeService = PrayerTimeService();

  Future<void> fetchWeatherByCity(String cityName) async {
    _isLoading = true;
    _errorMessage = null;
    _isCurrentUserLocation = false; // Data is for a searched city
    notifyListeners();

    try {
      // Ambil semua data secara bersamaan
      final weatherFuture = _weatherService.getWeatherByCity(cityName);
      final forecastFuture = _weatherService.getForecastByCity(cityName);

      _weather = await weatherFuture;
      final forecast = await forecastFuture;

      // Ambil data waktu sholat setelah mendapatkan nama kota dan negara
      _prayerTimes = await _prayerTimeService.getPrayerTimes(_weather!.cityName, _weather!.country);

      // Proses data forecast
      _processForecastData(forecast);

    } catch (e) {
      _errorMessage = "Gagal memuat data. Periksa kembali nama kota atau koneksi internet Anda.";
      print(e); // Untuk debugging
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchWeatherByLocation() async {
    // 1. Mulai loading, bersihkan semua data lama, dan update UI untuk menampilkan spinner
    _isLoading = true;
    _errorMessage = null;
    _isCurrentUserLocation = true; // Data is for the user's location
    _weather = null;
    _hourlyForecast = [];
    _dailyForecast = [];
    _prayerTimes = null;
    notifyListeners(); // <-- Panggilan ini akan langsung menampilkan loading indicator

    try {
      // 2. Ambil data cuaca utama berdasarkan lokasi
      final currentPositionWeather = await _weatherService.getWeatherByLocation();

      // 3. Setelah lokasi didapat, ambil sisa data (prakiraan & waktu sholat) secara paralel
      final forecastFuture = _weatherService.getForecastByLocation();
      final prayerTimesFuture = _prayerTimeService.getPrayerTimes(
        currentPositionWeather.cityName,
        currentPositionWeather.country,
      );

      // Tunggu keduanya selesai menggunakan Future.wait untuk efisiensi
      final results = await Future.wait([forecastFuture, prayerTimesFuture]);
      final forecast = results[0] as List<WeatherForecast>;
      final prayerTimes = results[1] as PrayerTimes;

      // 4. Semua data berhasil diambil. Update state dengan data baru.
      _weather = currentPositionWeather;
      _prayerTimes = prayerTimes;
      _processForecastData(forecast);
      _errorMessage = null; // Hapus pesan error lama jika ada

    } catch (e) {
      // 5. Jika terjadi error di tahap manapun, bersihkan data dan set pesan error
      _weather = null;
      _hourlyForecast = [];
      _dailyForecast = [];
      _prayerTimes = null;
      _isCurrentUserLocation = false; // Reset flag on failure
      _errorMessage = e.toString().replaceFirst("Exception: ", "");
      print("Error in fetchWeatherByLocation: $e"); // Untuk debugging

    } finally {
      // 6. Hentikan loading dan update UI untuk terakhir kalinya.
      // UI akan menampilkan data lengkap (jika sukses) atau pesan error (jika gagal).
      _isLoading = false;
      notifyListeners();
    }
  }

  void _processForecastData(List<WeatherForecast> forecast) {
    // Ambil 8 data pertama untuk forecast per jam (24 jam)
    _hourlyForecast = forecast.take(8).toList();

    // Proses data untuk forecast harian
    Map<int, WeatherForecast> dailyData = {};
    for (var item in forecast) {
      int day = item.dateTime.day;
      if (!dailyData.containsKey(day)) {
        dailyData[day] = item;
      }
    }
    _dailyForecast = dailyData.values.toList().take(5).toList(); // Ambil 5 hari
  }
}