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

/// Layanan pencarian kota dan prakiraan cuaca menggunakan Open-Meteo.
class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<CitySearchResult>> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': trimmed,
      'count': '5',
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

  Future<List<DailyWeather>> getForecast(
    double latitude,
    double longitude,
  ) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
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
      final daily = data['daily'] as Map<String, dynamic>?;
      if (daily == null) {
        throw const WeatherException('Data cuaca tidak tersedia.');
      }

      final times = (daily['time'] as List<dynamic>).cast<String>();
      final maxTemps = (daily['temperature_2m_max'] as List<dynamic>);
      final minTemps = (daily['temperature_2m_min'] as List<dynamic>);
      final rainProbs =
          (daily['precipitation_probability_max'] as List<dynamic>);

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
      return forecasts;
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
          reason: 'Peluang hujan mencapai $maxRain% (>= 60%).',
        ),
      );
    }

    if (minTemp < 15) {
      suggestions.add(
        WeatherSuggestion(
          itemName: 'Jaket Tebal',
          estimatedWeightKg: 0.8,
          recommendedPriority: 2,
          reason:
              'Suhu minimum turun hingga ${minTemp.toStringAsFixed(1)}°C (< 15°C).',
        ),
      );
    }

    if (maxTemp >= 30) {
      suggestions.add(
        WeatherSuggestion(
          itemName: 'Topi & Tabir Surya',
          estimatedWeightKg: 0.25,
          recommendedPriority: 2,
          reason:
              'Suhu maksimum mencapai ${maxTemp.toStringAsFixed(1)}°C (>= 30°C).',
        ),
      );
    }

    return suggestions;
  }
}
