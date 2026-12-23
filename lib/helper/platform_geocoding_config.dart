// @dart=3.0

import 'package:geocoding/geocoding.dart' as platform_geocoding;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_webapi/geocoding.dart';
import 'package:map_location_picker/map_location_picker.dart';

/// Uses Google Geocoding first, then Android/iOS native geocoder as fallback.
class PlatformGeoCodingConfig extends GeoCodingConfig {
  PlatformGeoCodingConfig({required String apiKey}) : super(apiKey: apiKey);

  static Future<GeocodingResult?> reverseGeocodePosition(
    LatLng position,
    String apiKey,
  ) async {
    final config = PlatformGeoCodingConfig(apiKey: apiKey);
    final response = await config.reverseGeocode(position);
    return response.$1;
  }

  @override
  Future<(GeocodingResult?, List<GeocodingResult>)> reverseGeocode(
    LatLng position,
  ) async {
    final googleResult = await super.reverseGeocode(position);
    if (googleResult.$1 != null) return googleResult;

    try {
      final placemarks = await platform_geocoding.placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isEmpty) return (null, <GeocodingResult>[]);

      final result = _fromPlacemark(placemarks.first, position);
      return (result, [result]);
    } catch (_) {
      return (null, <GeocodingResult>[]);
    }
  }

  static GeocodingResult _fromPlacemark(
    platform_geocoding.Placemark placemark,
    LatLng position,
  ) {
    final components = <AddressComponent>[];

    void addComponent(String? name, List<String> types) {
      final value = name?.trim();
      if (value == null || value.isEmpty) return;
      components.add(
        AddressComponent(types: types, longName: value, shortName: value),
      );
    }

    addComponent(placemark.administrativeArea, ['administrative_area_level_1']);
    addComponent(placemark.locality, ['locality']);
    addComponent(placemark.subAdministrativeArea, [
      'administrative_area_level_2',
    ]);
    addComponent(placemark.subLocality, ['sublocality']);
    addComponent(placemark.postalCode, ['postal_code']);
    addComponent(placemark.street, ['route']);
    addComponent(placemark.name, ['premise']);

    final formattedAddress = [
      placemark.name,
      placemark.street,
      placemark.subLocality,
      placemark.locality,
      placemark.administrativeArea,
      placemark.postalCode,
      placemark.country,
    ]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(', ');

    return GeocodingResult(
      geometry: Geometry(
        location: Location(lat: position.latitude, lng: position.longitude),
      ),
      placeId: '',
      formattedAddress:
          formattedAddress.isNotEmpty ? formattedAddress : null,
      addressComponents: components,
    );
  }
}
