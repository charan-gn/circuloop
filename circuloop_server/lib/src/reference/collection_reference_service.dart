import 'dart:convert';
import 'dart:io';

import '../generated/protocol.dart';

typedef ReferenceFetch = Future<Object?> Function(Uri uri);

/// Read-only collection planning data from public providers.
class CollectionReferenceService {
  CollectionReferenceService({ReferenceFetch? fetch, bool? dummyOnly})
    : _fetch = fetch ?? _fetchJson,
      _dummyOnly =
          dummyOnly ??
          (Platform.environment['CIRCULOOP_REFERENCE_DUMMY'] == 'true');

  final ReferenceFetch _fetch;
  final bool _dummyOnly;

  static Future<Object?> _fetchJson(Uri uri) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final request = await client
          .getUrl(uri)
          .timeout(const Duration(seconds: 6));
      final response = await request.close().timeout(
        const Duration(seconds: 6),
      );
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Provider returned ${response.statusCode}');
      }
      final body = await utf8.decoder
          .bind(response)
          .join()
          .timeout(const Duration(seconds: 6));
      return jsonDecode(body);
    } finally {
      client.close(force: true);
    }
  }

  Future<CollectionWeather> weather(double latitude, double longitude) async {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw ArgumentError(
        'Coordinates must be within latitude/longitude bounds.',
      );
    }
    if (!_dummyOnly) {
      try {
        final data =
            await _fetch(
                  Uri.https('api.open-meteo.com', '/v1/forecast', {
                    'latitude': '$latitude',
                    'longitude': '$longitude',
                    'current': 'temperature_2m,precipitation,wind_speed_10m',
                    'timezone': 'GMT',
                  }),
                )
                as Map<String, dynamic>;
        final current = data['current'] as Map<String, dynamic>;
        return CollectionWeather(
          temperatureC: (current['temperature_2m'] as num).toDouble(),
          precipitationMm: (current['precipitation'] as num).toDouble(),
          windKph: (current['wind_speed_10m'] as num).toDouble(),
          observedAt: '${current['time']}Z',
          source: 'Open-Meteo',
          isDummy: false,
        );
      } on Exception {
        // Return a labeled example when the provider cannot be reached.
      } on TypeError {
        // A changed provider response also uses the labeled example.
      }
    }
    return CollectionWeather(
      temperatureC: 25.0,
      precipitationMm: 0.0,
      windKph: 8.0,
      observedAt: '2026-01-01T12:00Z',
      source: 'Example',
      isDummy: true,
    );
  }

  Future<List<CollectionPlace>> searchPlaces(String query) async {
    final name = query.trim();
    if (name.length < 2 || name.length > 80) {
      throw ArgumentError('Place search must contain 2 to 80 characters.');
    }
    if (!_dummyOnly) {
      try {
        final data =
            await _fetch(
                  Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
                    'name': name,
                    'count': '10',
                    'language': 'en',
                    'format': 'json',
                  }),
                )
                as Map<String, dynamic>;
        final results = data['results'] as List? ?? const [];
        return results.map((item) {
          final place = item as Map<String, dynamic>;
          return CollectionPlace(
            name: place['name'] as String,
            countryCode: place['country_code'] as String? ?? '',
            latitude: (place['latitude'] as num).toDouble(),
            longitude: (place['longitude'] as num).toDouble(),
            source: 'Open-Meteo Geocoding',
            isDummy: false,
          );
        }).toList();
      } on Exception {
        // Fall back to an explicitly fictional search result.
      } on TypeError {
        // Handle an unexpected provider response.
      }
    }
    return [
      CollectionPlace(
        name: 'Example collection site',
        countryCode: '',
        latitude: 0.0,
        longitude: 0.0,
        source: 'Example',
        isDummy: true,
      ),
    ];
  }

  Future<List<CollectionHoliday>> holidays(String countryCode, int year) async {
    final code = countryCode.trim().toUpperCase();
    if (!RegExp(r'^[A-Z]{2}$').hasMatch(code) || year < 2000 || year > 2100) {
      throw ArgumentError(
        'Use a two-letter country code and a year from 2000 to 2100.',
      );
    }
    if (!_dummyOnly) {
      try {
        final data =
            await _fetch(
                  Uri.https(
                    'date.nager.at',
                    '/api/v3/PublicHolidays/$year/$code',
                  ),
                )
                as List;
        return data.map((item) {
          final holiday = item as Map<String, dynamic>;
          return CollectionHoliday(
            date: holiday['date'] as String,
            name: holiday['name'] as String,
            localName: holiday['localName'] as String,
            countryCode: code,
            source: 'Nager.Date',
            isDummy: false,
          );
        }).toList();
      } on Exception {
        // An unavailable or unsupported country uses a labeled example.
      } on TypeError {
        // Handle an unexpected provider response.
      }
    }
    return [
      CollectionHoliday(
        date: '$year-01-01',
        name: 'Example holiday',
        localName: 'Example holiday',
        countryCode: code,
        source: 'Example',
        isDummy: true,
      ),
    ];
  }
}
