import 'package:circuloop_server/src/reference/collection_reference_service.dart';
import 'package:test/test.dart';

void main() {
  test('maps provider responses and sends expected parameters', () async {
    final requested = <Uri>[];
    final service = CollectionReferenceService(
      dummyOnly: false,
      fetch: (uri) async {
        requested.add(uri);
        if (uri.host == 'api.open-meteo.com') {
          return {
            'current': {
              'temperature_2m': 21,
              'precipitation': 0.5,
              'wind_speed_10m': 12,
              'time': '2026-01-01T12:00',
            },
          };
        }
        if (uri.host == 'geocoding-api.open-meteo.com') {
          return {
            'results': [
              {
                'name': 'Pune',
                'country_code': 'IN',
                'latitude': 18.52,
                'longitude': 73.85,
              },
            ],
          };
        }
        return [
          {'date': '2026-01-01', 'name': 'New Year', 'localName': 'New Year'},
        ];
      },
    );
    final weather = await service.weather(18.52, 73.85);
    final places = await service.searchPlaces('Pune');
    final holidays = await service.holidays('in', 2026);
    expect(weather.temperatureC, 21);
    expect(weather.isDummy, isFalse);
    expect(places.single.countryCode, 'IN');
    expect(holidays.single.name, 'New Year');
    expect(requested.last.path, '/api/v3/PublicHolidays/2026/IN');
  });

  test('provider failure returns labeled examples', () async {
    final service = CollectionReferenceService(
      dummyOnly: false,
      fetch: (_) async => throw Exception('offline'),
    );
    expect((await service.weather(0, 0)).isDummy, isTrue);
    expect((await service.searchPlaces('Pune')).single.isDummy, isTrue);
    expect((await service.holidays('IN', 2026)).single.isDummy, isTrue);
  });

  test('rejects invalid inputs before fetching', () async {
    final service = CollectionReferenceService(
      dummyOnly: false,
      fetch: (_) async => fail('Unexpected provider request'),
    );
    await expectLater(service.weather(91, 0), throwsArgumentError);
    await expectLater(service.searchPlaces('a'), throwsArgumentError);
    await expectLater(service.holidays('../', 2026), throwsArgumentError);
  });

  test('dummy mode makes no external requests', () async {
    final service = CollectionReferenceService(
      dummyOnly: true,
      fetch: (_) async => fail('Unexpected provider request'),
    );
    expect((await service.weather(0, 0)).isDummy, isTrue);
  });
}
