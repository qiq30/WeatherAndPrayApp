// lib/views/weather_page.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/prayer_time_model.dart';
import '../models/weather_forecast_model.dart';
import '../models/weather_model.dart';
import '../providers/weather_provider.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _cityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WeatherProvider>(context, listen: false).fetchWeatherByLocation();
    });
  }

  String getWeatherIconUrl(String iconCode) {
    return 'https://openweathermap.org/img/wn/$iconCode@4x.png';
  }

  String _formatDuration(Duration duration) {
    duration = duration.abs();
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    String result = '';
    if (hours > 0) {
      result += '$hours jam ';
    }
    if (minutes > 0 || hours == 0) {
      result += '$minutes menit';
    }
    return result.trim();
  }

  String _formatGmtOffset(int timezoneInSeconds) {
    final int offsetHours = timezoneInSeconds ~/ 3600;
    if (offsetHours >= 0) {
      return "+$offsetHours";
    }
    return offsetHours.toString();
  }

  BoxDecoration _getDynamicBackground(Weather? weather) {
    if (weather == null) {
      return const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xff1C212D), Color(0xff334E68)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      );
    }

    final String icon = weather.icon;
    List<Color> colors;
    final bool isNight = icon.endsWith('n');

    if (icon.contains('01')) { // Cerah
      colors = isNight ? [const Color(0xff1A233A), const Color(0xff3C5168)] : [const Color(0xff4A90E2), const Color(0xff81C7F4)];
    } else if (icon.contains('02') || icon.contains('03') || icon.contains('04')) { // Berawan
      colors = isNight ? [const Color(0xff3E4B5B), const Color(0xff607D8B)] : [const Color(0xff7D95B6), const Color(0xffB0C4DE)];
    } else if (icon.contains('09') || icon.contains('10')) { // Hujan
      colors = isNight ? [const Color(0xff2A3B4B), const Color(0xff546E7A)] : [const Color(0xff546E7A), const Color(0xff90A4AE)];
    } else if (icon.contains('11')) { // Badai
      colors = [const Color(0xff273451), const Color(0xff4A5C6F)];
    } else if (icon.contains('13')) { // Salju
      colors = isNight ? [const Color(0xff495A75), const Color(0xff8393AF)] : [const Color(0xffBDBDBD), const Color(0xffEAEFF2)];
    } else if (icon.contains('50')) { // Kabut
      colors = isNight ? [const Color(0xff4A5C6F), const Color(0xff788A9C)] : [const Color(0xff9EABB9), const Color(0xffC5D0DC)];
    } else { // Default
      colors = [const Color(0xff1C212D), const Color(0xff334E68)];
    }

    return BoxDecoration(
      gradient: LinearGradient(
        colors: colors,
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    );
  }

  Color _getBoxColor(Weather? weather) {
    if (weather == null) {
      return const Color(0xff2A303C).withOpacity(0.7);
    }
    final bool isNight = weather.icon.endsWith('n');
    return isNight ? Colors.black.withOpacity(0.25) : Colors.white.withOpacity(0.2);
  }


  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final Color boxColor = _getBoxColor(weatherProvider.weather);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: _getDynamicBackground(weatherProvider.weather),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: ListView(
              children: [
                const SizedBox(height: 10),
                _buildSearchBar(boxColor),
                const SizedBox(height: 20),
                Consumer<WeatherProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading && provider.weather == null) {
                      return const Center(heightFactor: 15, child: CircularProgressIndicator(color: Colors.white));
                    }
                    if (provider.errorMessage != null && provider.weather == null) {
                      return Center(heightFactor: 15, child: Text(provider.errorMessage!, style: const TextStyle(color: Colors.red, fontSize: 18), textAlign: TextAlign.center));
                    }
                    if (provider.weather == null) {
                      return const Center(heightFactor: 15, child: Text('Mengambil data lokasi Anda...', style: TextStyle(color: Colors.white70, fontSize: 18)));
                    }

                    final weather = provider.weather!;
                    final countryName = weather.country == 'ID' ? 'Indonesia' : weather.country;

                    return Column(
                      key: ValueKey(weather.cityName),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${weather.cityName}, $countryName', style: GoogleFonts.plusJakartaSans(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white)),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              '${weather.temperature.round()}°C',
                              style: GoogleFonts.lato(fontSize: 80, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                            const SizedBox(width: 10),
                            Image.network(
                              getWeatherIconUrl(weather.icon),
                              width: 80,
                              height: 80,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(Icons.cloud_off, color: Colors.white70, size: 60);
                              },
                            ),
                          ],
                        ),

                        Text(
                            weather.mainCondition,
                            style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.w500, color: Colors.white70)
                        ),
                        const SizedBox(height: 30),

                        if (provider.hourlyForecast.isNotEmpty) ...[
                          _buildSectionTitle('Prakiraan Per Jam'),
                          _buildTemperatureTrend(provider.hourlyForecast),
                          _TemperatureChart(hourlyForecast: provider.hourlyForecast),
                          const SizedBox(height: 10),
                          _buildHourlyForecast(provider.hourlyForecast, boxColor),
                          const SizedBox(height: 30),
                        ],

                        if (provider.prayerTimes != null) ...[
                          _buildSectionTitle('Waktu Sholat (GMT${_formatGmtOffset(provider.weather!.timezone)})'),
                          // *** UPDATED WIDGET CALL ***
                          _buildPrayerTimes(provider.prayerTimes!, boxColor, provider.weather!, provider.isCurrentUserLocation),
                          const SizedBox(height: 30),
                        ],

                        if (provider.dailyForecast.isNotEmpty) ...[
                          _buildSectionTitle('Prakiraan 5 Hari'),
                          _buildDailyForecast(provider.dailyForecast, boxColor),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(Color boxColor) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _cityController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Masukkan nama kota...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
              filled: true,
              fillColor: boxColor,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              suffixIcon: IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {
                  if (_cityController.text.isNotEmpty) {
                    Provider.of<WeatherProvider>(context, listen: false).fetchWeatherByCity(_cityController.text);
                    _cityController.clear();
                    FocusScope.of(context).unfocus();
                  }
                },
              ),
            ),
            onSubmitted: (value) {
              if (value.isNotEmpty) {
                Provider.of<WeatherProvider>(context, listen: false).fetchWeatherByCity(value);
                _cityController.clear();
              }
            },
          ),
        ),
        const SizedBox(width: 10),
        Container(
          decoration: BoxDecoration(
              color: boxColor,
              borderRadius: BorderRadius.circular(15)
          ),
          child: IconButton(
            icon: const Icon(Icons.location_on, color: Colors.white, size: 30),
            onPressed: () {
              Provider.of<WeatherProvider>(context, listen: false).fetchWeatherByLocation();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(blurRadius: 2, color: Colors.black.withOpacity(0.5))])),
    );
  }

  Widget _buildTemperatureTrend(List<WeatherForecast> hourlyForecast) {
    if (hourlyForecast.length < 2) return const SizedBox.shrink();

    final startTemp = hourlyForecast.first.temperature;
    final endTemp = hourlyForecast.last.temperature;
    final difference = endTemp - startTemp;

    String trendText;
    Color trendColor;

    if (difference.abs() < 1) {
      trendText = "Suhu cenderung stabil dalam 8 jam ke depan.";
      trendColor = Colors.white70;
    } else if (difference > 0) {
      trendText = "Suhu akan naik sekitar ${difference.toStringAsFixed(1)}°C dalam 8 jam ke depan.";
      trendColor = Colors.orangeAccent;
    } else {
      trendText = "Suhu akan turun sekitar ${difference.abs().toStringAsFixed(1)}°C dalam 8 jam ke depan.";
      trendColor = Colors.lightBlueAccent;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        trendText,
        style: TextStyle(color: trendColor, fontSize: 14, shadows: [Shadow(blurRadius: 2, color: Colors.black.withOpacity(0.5))]),
      ),
    );
  }

  Widget _buildHourlyForecast(List<WeatherForecast> hourlyForecast, Color boxColor) {
    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: hourlyForecast.length,
        itemBuilder: (context, index) {
          final forecast = hourlyForecast[index];
          return Container(
            width: 80,
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: boxColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(DateFormat.j().format(forecast.dateTime), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                Image.network(getWeatherIconUrl(forecast.icon), width: 50, height: 50),
                Text('${forecast.temperature.round()}°', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDailyForecast(List<WeatherForecast> dailyForecast, Color boxColor) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: dailyForecast.length,
      itemBuilder: (context, index) {
        final forecast = dailyForecast[index];
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
              color: boxColor,
              borderRadius: BorderRadius.circular(15)
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('EEEE', 'id_ID').format(forecast.dateTime),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Row(
                children: [
                  Image.network(getWeatherIconUrl(forecast.icon), width: 40, height: 40),
                  const SizedBox(width: 10),
                  Text(
                    '${forecast.temperature.round()}°C',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }


  Widget _buildPrayerTimes(PrayerTimes prayerTimes, Color boxColor, Weather weather, bool isUserLocation) {
    final DateTime referenceNow;
    if (isUserLocation) {
      // Jika menggunakan lokasi pengguna, gunakan waktu lokal perangkat.
      referenceNow = DateTime.now();
    } else {
      // Jika mencari kota, hitung waktu saat ini di kota tersebut.
      // Hasilnya akan berupa DateTime dalam format UTC.
      final timezoneOffset = Duration(seconds: weather.timezone);
      referenceNow = DateTime.now().toUtc().add(timezoneOffset);
    }

    // *** FUNGSI INI DIPERBAIKI ***
    // Fungsi untuk mengubah string waktu sholat (misal: "13:05") menjadi objek DateTime.
    DateTime parsePrayerTime(String time) {
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      // Jika waktu referensi adalah UTC (untuk kota yang dicari),
      // maka buat juga objek DateTime waktu sholat dalam format UTC.
      if (referenceNow.isUtc) {
        return DateTime.utc(
          referenceNow.year,
          referenceNow.month,
          referenceNow.day,
          hour,
          minute,
        );
      } else {
        // Jika tidak, gunakan waktu lokal (untuk lokasi GPS pengguna).
        return DateTime(
          referenceNow.year,
          referenceNow.month,
          referenceNow.day,
          hour,
          minute,
        );
      }
    }

    final prayerData = {
      'Imsak': parsePrayerTime(prayerTimes.imsak),
      'Subuh': parsePrayerTime(prayerTimes.fajr),
      'Terbit': parsePrayerTime(prayerTimes.sunrise),
      'Dzuhur': parsePrayerTime(prayerTimes.dhuhr),
      'Ashar': parsePrayerTime(prayerTimes.asr),
      'Maghrib': parsePrayerTime(prayerTimes.maghrib),
      'Isya': parsePrayerTime(prayerTimes.isha),
    };

    MapEntry<String, DateTime>? nextPrayer;
    MapEntry<String, DateTime>? lastPassedPrayer;

    // Cari waktu sholat berikutnya dan terakhir berdasarkan 'referenceNow'
    for (final entry in prayerData.entries) {
      if (entry.value.isAfter(referenceNow)) {
        if (nextPrayer == null) {
          nextPrayer = entry;
        }
      } else {
        lastPassedPrayer = entry;
      }
    }

    // Jika tidak ada sholat berikutnya hari ini (setelah Isya),
    // maka sholat berikutnya adalah Subuh besok.
    if (nextPrayer == null) {
      final subuhTomorrow = prayerData['Subuh']!.add(const Duration(days: 1));
      nextPrayer = MapEntry('Subuh', subuhTomorrow);
    }

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: boxColor,
          borderRadius: BorderRadius.circular(15)
      ),
      child: Column(
        children: prayerData.entries.map((entry) {
          final isNext = entry.key == nextPrayer!.key && entry.value.day == nextPrayer.value.day;
          final isLastPassed = lastPassedPrayer != null && entry.key == lastPassedPrayer.key;

          String? status;
          if (isNext) {
            // Selisih dihitung terhadap 'referenceNow' yang sudah disesuaikan zona waktunya.
            final diff = nextPrayer.value.difference(referenceNow);
            status = 'Dalam ${_formatDuration(diff)}';
          } else if (isLastPassed) {
            final diff = referenceNow.difference(lastPassedPrayer.value);
            status = 'Sudah lewat ${_formatDuration(diff)}';
          }

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.key,
                  style: TextStyle(
                    color: isNext ? Colors.cyanAccent : Colors.white,
                    fontSize: 16,
                    fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      DateFormat.Hm().format(entry.value),
                      style: TextStyle(
                        color: isNext ? Colors.cyanAccent : Colors.white,
                        fontSize: 16,
                        fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    if (status != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: isNext ? Colors.cyanAccent.withOpacity(0.8) : Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TemperatureChart extends StatefulWidget {
  final List<WeatherForecast> hourlyForecast;

  const _TemperatureChart({required this.hourlyForecast});

  @override
  State<_TemperatureChart> createState() => _TemperatureChartState();
}

class _TemperatureChartState extends State<_TemperatureChart> {
  @override
  Widget build(BuildContext context) {
    final double chartContentWidth = widget.hourlyForecast.length * 55.0;

    return SizedBox(
      height: 200,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Container(
          width: chartContentWidth,
          padding: const EdgeInsets.only(top: 20, right: 25, left: 25, bottom: 10),
          child: LineChart(
            mainData(),
          ),
        ),
      ),
    );
  }

  LineChartData mainData() {
    List<Color> gradientColors = [Colors.cyan, Colors.blue];

    return LineChartData(
      clipData: FlClipData.none(),
      lineTouchData: LineTouchData(
        handleBuiltInTouches: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (LineBarSpot touchedSpot) => const Color(0xff344154).withOpacity(0.9),
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
            return touchedBarSpots.map((barSpot) {
              final forecast = widget.hourlyForecast[barSpot.spotIndex];
              return LineTooltipItem(
                '${forecast.temperature.round()}°C\n',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                children: [
                  TextSpan(
                    text: DateFormat.Hm().format(forecast.dateTime),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.normal,
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            }).toList();
          },
        ),
      ),
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index >= 0 && index < widget.hourlyForecast.length) {
                final forecast = widget.hourlyForecast[index];
                if (index % 2 == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      DateFormat.j().format(forecast.dateTime),
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  );
                }
              }
              return const Text('');
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: List.generate(widget.hourlyForecast.length, (index) {
            return FlSpot(index.toDouble(), widget.hourlyForecast[index].temperature);
          }),
          isCurved: true,
          gradient: LinearGradient(colors: gradientColors),
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) =>
                FlDotCirclePainter(radius: 2, color: Colors.white.withOpacity(0.5)),
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: gradientColors.map((color) => color.withOpacity(0.3)).toList(),
            ),
          ),
        ),
      ],
    );
  }
}