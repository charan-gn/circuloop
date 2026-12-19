import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

/// Two free, key-less public APIs:
///  * Open-Meteo (https://open-meteo.com) — 3-day rain forecast for pickups.
///  * OpenStreetMap Overpass (https://overpass-api.de) — real recycling
///    drop-off points (`amenity=recycling`) around a location.

class WeatherDay {
  const WeatherDay(this.date, this.rainPct, this.tempMaxC);
  final DateTime date;
  final int rainPct;
  final double tempMaxC;
}

class RecyclingPoint {
  const RecyclingPoint(this.name, this.lat, this.lon, this.distanceKm, this.accepts);
  final String name;
  final double lat;
  final double lon;
  final double distanceKm;
  final List<String> accepts;
}

class City {
  const City(this.name, this.lat, this.lon);
  final String name;
  final double lat;
  final double lon;
}

const kCities = <City>[
  City('Hyderabad', 17.3850, 78.4867),
  City('Bengaluru', 12.9716, 77.5946),
  City('Delhi', 28.6139, 77.2090),
  City('Mumbai', 19.0760, 72.8777),
  City('Chennai', 13.0827, 80.2707),
];

abstract interface class NearbyApi {
  Future<List<WeatherDay>> weather(double lat, double lon);
  Future<List<RecyclingPoint>> recyclers(double lat, double lon, {int radiusM = 8000});
}

class PublicNearbyApi implements NearbyApi {
  PublicNearbyApi({http.Client? client}) : _http = client ?? http.Client();
  final http.Client _http;

  @override
  Future<List<WeatherDay>> weather(double lat, double lon) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$lat',
      'longitude': '$lon',
      'daily': 'precipitation_probability_max,temperature_2m_max',
      'forecast_days': '3',
      'timezone': 'auto',
    });
    final res = await _http.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) throw Exception('weather ${res.statusCode}');
    final d = (jsonDecode(res.body) as Map<String, dynamic>)['daily'] as Map<String, dynamic>;
    final days = (d['time'] as List).cast<String>();
    final rain = (d['precipitation_probability_max'] as List).map((e) => (e as num?) ?? 0).toList();
    final temp = (d['temperature_2m_max'] as List).map((e) => (e as num?) ?? 0).toList();
    return [
      for (var i = 0; i < days.length; i++)
        WeatherDay(DateTime.parse(days[i]), rain[i].round(), temp[i].toDouble()),
    ];
  }

  @override
  Future<List<RecyclingPoint>> recyclers(double lat, double lon, {int radiusM = 8000}) async {
    final query = '[out:json][timeout:15];'
        '(node(around:$radiusM,$lat,$lon)["amenity"="recycling"];'
        'node(around:$radiusM,$lat,$lon)["shop"="scrap_yard"];);out 40;';
    final uri = Uri.https('overpass-api.de', '/api/interpreter', {'data': query});
    final res = await _http.get(uri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw Exception('overpass ${res.statusCode}');
    final els = (jsonDecode(res.body) as Map<String, dynamic>)['elements'] as List;
    final out = <RecyclingPoint>[];
    for (final e in els) {
      final m = e as Map<String, dynamic>;
      final plat = (m['lat'] as num?)?.toDouble();
      final plon = (m['lon'] as num?)?.toDouble();
      if (plat == null || plon == null) continue;
      final tags = (m['tags'] as Map?)?.cast<String, dynamic>() ?? const {};
      final accepts = <String>[
        for (final k in tags.keys)
          if (k.startsWith('recycling:') && tags[k] == 'yes') k.substring(10).replaceAll('_', ' '),
      ];
      out.add(RecyclingPoint(
        (tags['name'] as String?) ?? (tags['operator'] as String?) ?? 'Recycling point',
        plat,
        plon,
        _km(lat, lon, plat, plon),
        accepts,
      ));
    }
    out.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return out;
  }
}

double _km(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.sqrt(a.toDouble()));
}
