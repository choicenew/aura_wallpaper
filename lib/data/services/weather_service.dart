// lib/data/services/weather_service.dart

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:aura_wallpaper/domain/engine/algorithm_types.dart';

class WeatherService {
  static const String _baseUrl = "https://api.open-meteo.com/v1/forecast";

  Future<AtmosphereState> fetchCurrentWeather(
      {required double lat, required double lng}) async {
    // 1. Forecast URL
    final forecastUrl = Uri.parse(
        "$_baseUrl?latitude=$lat&longitude=$lng&current=temperature_2m,apparent_temperature,relative_humidity_2m,surface_pressure,weather_code,is_day,wind_speed_10m,wind_gusts_10m,visibility,cloud_cover,uv_index&daily=sunset&timezone=auto");

    // 2. Air Quality URL
    final aqiUrl = Uri.parse(
        "https://air-quality-api.open-meteo.com/v1/air-quality?latitude=$lat&longitude=$lng&current=us_aqi,pm10,pm2_5,grass_pollen,carbon_monoxide,nitrogen_dioxide,sulphur_dioxide,ozone&timezone=auto");

    try {
      // 3. Parallel Execution
      final results = await Future.wait([
        http.get(forecastUrl),
        http.get(aqiUrl),
      ]);

      final forecastRes = results[0];
      final aqiRes = results[1];

      // 4. Parse Forecast
      Map<String, dynamic> current = {};
      Map<String, dynamic> daily = {};

      if (forecastRes.statusCode == 200) {
        final json = jsonDecode(forecastRes.body);
        current = json['current'] ?? {};
        daily = json['daily'] ?? {};
      }

      // 5. Parse AQI
      Map<String, dynamic> currentAqi = {};
      if (aqiRes.statusCode == 200) {
        final json = jsonDecode(aqiRes.body);
        currentAqi = json['current'] ?? {};
      }

      DateTime? sunsetTime;
      if (daily['sunset'] != null && (daily['sunset'] as List).isNotEmpty) {
        sunsetTime = DateTime.tryParse(daily['sunset'][0]);
      }

      // 6. Construct Full State
      return AtmosphereState(
        temperature: (current['temperature_2m'] as num? ?? 20).toDouble(),
        apparentTemp:
            (current['apparent_temperature'] as num? ?? 20).toDouble(),
        humidity: (current['relative_humidity_2m'] as num? ?? 50).toInt(),
        pressure: (current['surface_pressure'] as num? ?? 1013).toDouble(),
        windSpeed: (current['wind_speed_10m'] as num? ?? 0).toDouble(),
        windGusts: (current['wind_gusts_10m'] as num? ?? 0).toDouble(),
        visibility: (current['visibility'] as num? ?? 10000).toDouble(),
        uvIndex: (current['uv_index'] as num? ?? 0).toDouble(),
        cloudCover: (current['cloud_cover'] as num? ?? 0).toInt(),
        weatherCode: (current['weather_code'] as num? ?? 0).toInt(),
        isDay: (current['is_day'] as num? ?? 1) == 1,
        sunset: sunsetTime,
        // AQI Fields
        aqiUS: (currentAqi['us_aqi'] as num? ?? 0).toDouble(),
        pm2_5: (currentAqi['pm2_5'] as num? ?? 0).toDouble(),
        pollen: (currentAqi['grass_pollen'] as num? ?? 0).toDouble(),
        pollutionLevel: (currentAqi['nitrogen_dioxide'] as num? ?? 0)
            .toDouble(), // Simplified proxy
      );
    } catch (e) {
      debugPrint("Weather/AQI fetch failed: $e");
      // Fallback default
      return AtmosphereState(
        temperature: 20,
        apparentTemp: 20,
        humidity: 50,
        pressure: 1013,
        windSpeed: 0,
        windGusts: 0,
        visibility: 10000,
        uvIndex: 0,
        cloudCover: 0,
        weatherCode: 0,
        isDay: true,
        aqiUS: 0,
        pm2_5: 0,
      );
    }
  }
}
