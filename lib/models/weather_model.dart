// lib/models/weather_model.dart

class Weather {
  final String cityName;
  final String country;
  final double temperature;
  final String mainCondition;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;
  final int timezone; // <-- TAMBAHKAN INI

  Weather({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.mainCondition,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.timezone, // <-- TAMBAHKAN INI
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'] ?? 'Unknown City',
      country: json['sys']['country'] ?? 'N/A',
      temperature: (json['main']['temp'] as num).toDouble(),
      mainCondition: json['weather'][0]['main'] ?? '',
      description: json['weather'][0]['description'] ?? '',
      icon: json['weather'][0]['icon'] ?? '',
      humidity: json['main']['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      timezone: json['timezone'] ?? 0, // <-- TAMBAHKAN INI (offset dalam detik)
    );
  }
}