// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weatherprayapp/providers/weather_provider.dart';
import 'package:weatherprayapp/views/weather_page.dart';
import 'package:intl/date_symbol_data_local.dart'; // <-- IMPOR INI

void main() {
  // Inisialisasi locale untuk format tanggal dan waktu Indonesia
  initializeDateFormatting('id_ID', null).then((_) { // <-- TAMBAHKAN INI
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => WeatherProvider(),
      child: MaterialApp(
        title: 'Weather App',
        theme: ThemeData(
          useMaterial3: true,
          primarySwatch: Colors.blue,
        ),
        debugShowCheckedModeBanner: false,
        home: const WeatherPage(),
      ),
    );
  }
}