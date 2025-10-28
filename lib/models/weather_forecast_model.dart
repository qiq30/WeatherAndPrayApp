// lib/models/weather_forecast_model.dart

class WeatherForecast {
  final DateTime dateTime;
  final double temperature;
  final String description;
  final String icon;

  WeatherForecast({
    required this.dateTime,
    required this.temperature,
    required this.description,
    required this.icon,
  });

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    return WeatherForecast(
      dateTime: DateTime.fromMillisecondsSinceEpoch((json['dt'] as int) * 1000),
      temperature: (json['main']['temp'] as num).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      icon: json['weather'][0]['icon'] ?? '',
    );
  }
}


