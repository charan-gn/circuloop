import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../reference/collection_reference_service.dart';

/// External planning information. These queries never modify ledger lots.
class CollectionReferenceEndpoint extends Endpoint {
  Future<CollectionWeather> weather(
    Session session,
    double latitude,
    double longitude,
  ) => CollectionReferenceService().weather(latitude, longitude);

  Future<List<CollectionPlace>> searchPlaces(Session session, String query) =>
      CollectionReferenceService().searchPlaces(query);

  Future<List<CollectionHoliday>> holidays(
    Session session,
    String countryCode,
    int year,
  ) => CollectionReferenceService().holidays(countryCode, year);
}
