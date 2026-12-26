import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Hasil pencarian kota dari Open-Meteo Geocoding API.
class CitySearchResult {
  final String name;
  final String? country;
  final String? admin1;
  final double latitude;
  final double longitude;

  const CitySearchResult({
    required this.name,
    this.country,
    this.admin1,
    required this.latitude,
    required this.longitude,
  });

  String get displayName {
    final parts = <String>[name];
    if (admin1 != null && admin1!.isNotEmpty && admin1 != name) {
      parts.add(admin1!);
    }
    if (country != null && country!.isNotEmpty) {
      parts.add(country!);
    }
    return parts.join(', ');
  }

  factory CitySearchResult.fromJson(Map<String, dynamic> json) {
    return CitySearchResult(
      name: json['name'] as String,
      country: json['country'] as String?,
      admin1: json['admin1'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}

/// Kondisi cuaca real-time saat ini dari Open-Meteo.
class CurrentWeather {
  final double temperatureC;
  final int humidityPercent;
  final double windSpeedKmh;
  final int weatherCode;
  final DateTime observedAt;

  const CurrentWeather({
    required this.temperatureC,
    required this.humidityPercent,
    required this.windSpeedKmh,
    required this.weatherCode,
    required this.observedAt,
  });

  String get conditionLabel => WeatherService.describeWeatherCode(weatherCode);
}

/// Prakiraan cuaca harian dari Open-Meteo Forecast API.
class DailyWeather {
  final DateTime date;
  final double maxTempC;
  final double minTempC;
  final int maxRainProb;

  const DailyWeather({
    required this.date,
    required this.maxTempC,
    required this.minTempC,
    required this.maxRainProb,
  });
}

/// Paket lengkap cuaca saat ini + prakiraan harian.
class WeatherBundle {
  final CurrentWeather? current;
  final List<DailyWeather> daily;

  const WeatherBundle({required this.current, required this.daily});
}

/// Saran barang bawaan berdasarkan kondisi cuaca tujuan.
class WeatherSuggestion {
  final String itemName;
  final double estimatedWeightKg;
  final int recommendedPriority;
  final String reason;

  const WeatherSuggestion({
    required this.itemName,
    required this.estimatedWeightKg,
    required this.recommendedPriority,
    required this.reason,
  });
}

/// Exception khusus untuk kegagalan jaringan atau API cuaca.
class WeatherException implements Exception {
  final String message;

  const WeatherException(this.message);

  @override
  String toString() => message;
}

/// Layanan pencarian kota, cuaca real-time Open-Meteo, dan foto destinasi.
class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  static String describeWeatherCode(int code) {
    if (code == 0) return 'Cerah';
    if (code <= 3) return 'Cerah berawan';
    if (code == 45 || code == 48) return 'Berkabut';
    if (code >= 51 && code <= 57) return 'Gerimis';
    if (code >= 61 && code <= 67) return 'Hujan';
    if (code >= 71 && code <= 77) return 'Salju';
    if (code >= 80 && code <= 82) return 'Hujan deras';
    if (code >= 95) return 'Badai petir';
    return 'Berawan';
  }

  Future<List<CitySearchResult>> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    // Ambil bagian pertama jika format "Kota, Negara" agar geocoding akurat
    final searchTerm = trimmed.split(',').first.trim();
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': searchTerm,
      'count': '5',
      'language': 'id',
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw const WeatherException(
          'Gagal mencari kota. Server sedang bermasalah.',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final results = data['results'] as List<dynamic>?;
      if (results == null || results.isEmpty) {
        return [];
      }

      return results
          .map((e) => CitySearchResult.fromJson(e as Map<String, dynamic>))
          .toList();
    } on TimeoutException {
      throw const WeatherException(
        'Koneksi timeout saat mencari kota. Periksa internet Anda.',
      );
    } on http.ClientException {
      throw const WeatherException(
        'Tidak ada koneksi internet. Kota tetap bisa diisi manual.',
      );
    } catch (e) {
      if (e is WeatherException) rethrow;
      throw const WeatherException('Terjadi kesalahan saat mencari kota.');
    }
  }

  /// Mengambil cuaca real-time saat ini sekaligus prakiraan 7 hari ke depan.
  Future<WeatherBundle> getWeatherBundle(
    double latitude,
    double longitude,
  ) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current':
          'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
      'daily':
          'temperature_2m_max,temperature_2m_min,precipitation_probability_max',
      'timezone': 'auto',
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw const WeatherException(
          'Gagal memuat prakiraan cuaca dari Open-Meteo.',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      CurrentWeather? currentWeather;
      final current = data['current'] as Map<String, dynamic>?;
      if (current != null) {
        currentWeather = CurrentWeather(
          temperatureC: (current['temperature_2m'] as num?)?.toDouble() ?? 0.0,
          humidityPercent:
              (current['relative_humidity_2m'] as num?)?.toInt() ?? 0,
          windSpeedKmh: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0.0,
          weatherCode: (current['weather_code'] as num?)?.toInt() ?? 0,
          observedAt:
              DateTime.tryParse(current['time'] as String? ?? '') ??
              DateTime.now(),
        );
      }

      final daily = data['daily'] as Map<String, dynamic>?;
      if (daily == null) {
        throw const WeatherException('Data cuaca tidak tersedia.');
      }

      final times = (daily['time'] as List<dynamic>).cast<String>();
      final maxTemps = daily['temperature_2m_max'] as List<dynamic>;
      final minTemps = daily['temperature_2m_min'] as List<dynamic>;
      final rainProbs =
          daily['precipitation_probability_max'] as List<dynamic>;

      final forecasts = <DailyWeather>[];
      for (var i = 0; i < times.length; i++) {
        forecasts.add(
          DailyWeather(
            date: DateTime.parse(times[i]),
            maxTempC: (maxTemps[i] as num?)?.toDouble() ?? 0.0,
            minTempC: (minTemps[i] as num?)?.toDouble() ?? 0.0,
            maxRainProb: (rainProbs[i] as num?)?.toInt() ?? 0,
          ),
        );
      }
      return WeatherBundle(current: currentWeather, daily: forecasts);
    } on TimeoutException {
      throw const WeatherException(
        'Koneksi timeout saat memuat cuaca. Coba lagi nanti.',
      );
    } on http.ClientException {
      throw const WeatherException(
        'Tidak ada koneksi internet. Fitur bagasi tetap berjalan offline.',
      );
    } catch (e) {
      if (e is WeatherException) rethrow;
      throw const WeatherException('Gagal memproses data cuaca.');
    }
  }

  Future<List<DailyWeather>> getForecast(
    double latitude,
    double longitude,
  ) async {
    final bundle = await getWeatherBundle(latitude, longitude);
    return bundle.daily;
  }

  /// Mengambil foto destinasi otomatis (gratis, tanpa API key) dari Wikipedia REST API.
  Future<String?> fetchDestinationImageUrl(String destination) async {
    final city = destination.split(',').first.trim();
    if (city.isEmpty) return null;

    final encoded = Uri.encodeComponent(city.replaceAll(' ', '_'));
    final uri = Uri.https(
      'en.wikipedia.org',
      '/api/rest_v1/page/summary/$encoded',
    );

    try {
      final response = await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 6));
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final thumb = data['thumbnail'] as Map<String, dynamic>?;
      final original = data['originalimage'] as Map<String, dynamic>?;
      return (thumb?['source'] as String?) ?? (original?['source'] as String?);
    } catch (_) {
      return null;
    }
  }

  /// Menghasilkan saran barang bawaan sesuai aturan cuaca pada blueprint.
  static List<WeatherSuggestion> buildSuggestions(List<DailyWeather> forecasts) {
    if (forecasts.isEmpty) return [];

    final maxRain = forecasts
        .map((f) => f.maxRainProb)
        .reduce((a, b) => a > b ? a : b);
    final minTemp = forecasts
        .map((f) => f.minTempC)
        .reduce((a, b) => a < b ? a : b);
    final maxTemp = forecasts
        .map((f) => f.maxTempC)
        .reduce((a, b) => a > b ? a : b);

    final suggestions = <WeatherSuggestion>[];

    if (maxRain >= 60) {
      suggestions.add(
        WeatherSuggestion(
          itemName: 'Payung / Jas Hujan',
          estimatedWeightKg: 0.35,
          recommendedPriority: 2,
          reason: 'Peluang hujan tinggi ($maxRain%).',
        ),
      );
    }

    if (minTemp < 15) {
      final minStr = minTemp.toStringAsFixed(1).replaceAll('.', ',');
      suggestions.add(
        WeatherSuggestion(
          itemName: 'Jaket Tebal',
          estimatedWeightKg: 0.8,
          recommendedPriority: 2,
          reason: 'Suhu minimum turun hingga $minStr°C.',
        ),
      );
    }

    if (maxTemp >= 30) {
      final maxStr = maxTemp.toStringAsFixed(1).replaceAll('.', ',');
      suggestions.add(
        WeatherSuggestion(
          itemName: 'Topi & Tabir Surya',
          estimatedWeightKg: 0.25,
          recommendedPriority: 2,
          reason: 'Cuaca cukup terik hingga $maxStr°C.',
        ),
      );
    }

    return suggestions;
  }
}
