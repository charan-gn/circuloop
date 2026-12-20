# Collection planning APIs

The Serverpod client exposes `client.collectionReference` for planning collection
routes and schedules. These read-only calls leave lot records unchanged.

- `weather(latitude, longitude)` returns temperature in °C, precipitation in mm,
  wind speed in km/h and the UTC model timestamp from Open-Meteo.
- `searchPlaces(query)` returns up to ten matching locations and coordinates
  from Open-Meteo Geocoding.
- `holidays(countryCode, year)` returns public holidays from Nager.Date using
  a two-letter country code. Supported countries depend on the provider.

Each result includes `source` and `isDummy`. Provider failures return labeled
example values. Dummy weather and holidays are unsuitable for operational
decisions. An empty place result means the provider found no matches.

Set `CIRCULOOP_REFERENCE_DUMMY=true` to run without external requests.
Open-Meteo's free hosted service is intended for non-commercial use. Review
its terms and arrange commercial access if needed. No API keys are required
for the public endpoints used here.

Provider documentation

- https://open-meteo.com/en/docs
- https://open-meteo.com/en/docs/geocoding-api
- https://github.com/nager/Nager.Date
