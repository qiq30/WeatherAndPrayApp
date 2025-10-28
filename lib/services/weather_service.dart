// lib/services/weather_service.dart

import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../models/weather_forecast_model.dart';

class WeatherService {
  static const _baseUrl = 'https://api.openweathermap.org/data/2.5';
  final String apiKey;

  WeatherService(this.apiKey);

  // Fungsi untuk mendapatkan posisi & menangani izin (menghindari duplikasi kode)
  Future<Position> _getCurrentPosition() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Akses lokasi ditolak. Fitur lokasi tidak dapat digunakan.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Akses lokasi diblokir permanen. Harap aktifkan di pengaturan aplikasi.');
    }
    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Future<Weather> getWeatherByCity(String cityName) async {
    final response = await http.get(Uri.parse('$_baseUrl/weather?q=$cityName&appid=$apiKey&units=metric'));
    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal memuat cuaca saat ini untuk kota.');
    }
  }

  Future<List<WeatherForecast>> getForecastByCity(String cityName) async {
    final response = await http.get(Uri.parse('$_baseUrl/forecast?q=$cityName&appid=$apiKey&units=metric'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> list = data['list'];
      return list.map((item) => WeatherForecast.fromJson(item)).toList();
    } else {
      throw Exception('Gagal memuat prakiraan cuaca untuk kota.');
    }
  }

  // FUNGSI BARU: Hanya mengambil cuaca saat ini berdasarkan lokasi
  Future<Weather> getWeatherByLocation() async {
    final position = await _getCurrentPosition();
    final response = await http.get(Uri.parse(
        '$_baseUrl/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$apiKey&units=metric'));
    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal memuat cuaca saat ini untuk lokasi Anda.');
    }
  }

  // FUNGSI BARU: Hanya mengambil prakiraan cuaca berdasarkan lokasi
  Future<List<WeatherForecast>> getForecastByLocation() async {
    final position = await _getCurrentPosition();
    final response = await http.get(Uri.parse(
        '$_baseUrl/forecast?lat=${position.latitude}&lon=${position.longitude}&appid=$apiKey&units=metric'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> list = data['list'];
      return list.map((item) => WeatherForecast.fromJson(item)).toList();
    } else {
      throw Exception('Gagal memuat prakiraan cuaca untuk lokasi Anda.');
    }
  }

// HAPUS FUNGSI LAMA getWeatherAndForecastByLocation()
}