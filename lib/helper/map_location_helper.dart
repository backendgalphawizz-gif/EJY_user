import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_webapi/geocoding.dart';
import 'package:map_location_picker/map_location_picker.dart';

/// Parsed address from Google geocoding / map picker.
class PickedLocation {
  final String formattedAddress;
  final double lat;
  final double lng;
  final String? state;
  final String? city;
  final String? area;
  final String? pincode;

  const PickedLocation({
    required this.formattedAddress,
    required this.lat,
    required this.lng,
    this.state,
    this.city,
    this.area,
    this.pincode,
  });
}

class MapLocationHelper {
  MapLocationHelper._();

  static const String googleMapsApiKey =
      'AIzaSyBWG0ZCi63QT7H6rDeP7FUTxP12GHhwrZM';

  static const LatLng _fallbackPosition = LatLng(22.7196, 75.8577);

  static bool hasValidCoords(double? lat, double? lng) {
    if (lat == null || lng == null) return false;
    if (lat.abs() < 0.0001 && lng.abs() < 0.0001) return false;
    return true;
  }

  static PickedLocation fromGeocodingResult(GeocodingResult result) {
    String? state;
    String? city;
    String? area;
    String? pincode;
    String? adminLevel2;
    String? adminLevel3;

    for (final component in result.addressComponents ?? <AddressComponent>[]) {
      final types = component.types;
      final name = component.longName?.trim();
      if (name == null || name.isEmpty) continue;

      if (types.contains('administrative_area_level_1')) {
        state = name;
      } else if (types.contains('locality') ||
          types.contains('postal_town')) {
        city = name;
      } else if (types.contains('administrative_area_level_2')) {
        adminLevel2 = name;
      } else if (types.contains('administrative_area_level_3')) {
        adminLevel3 = name;
      } else if (types.contains('sublocality_level_1') ||
          types.contains('sublocality') ||
          types.contains('neighborhood')) {
        area ??= name;
      } else if (types.contains('postal_code')) {
        pincode = name;
      }
    }

    // India: city is often in admin_level_2/3 when locality is missing.
    city ??= adminLevel2 ?? adminLevel3;

    return PickedLocation(
      formattedAddress: result.formattedAddress ?? '',
      lat: result.geometry?.location.lat ?? 0,
      lng: result.geometry?.location.lng ?? 0,
      state: state,
      city: city,
      area: area,
      pincode: pincode,
    );
  }

  static Future<bool> _ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return false;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  static Future<LatLng?> getCurrentLatLng() async {
    try {
      if (!await _ensurePermission()) return null;
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      return LatLng(position.latitude, position.longitude);
    } catch (_) {
      return null;
    }
  }

  /// Saved coords first; otherwise device GPS; otherwise Indore fallback.
  static Future<LatLng> resolveInitialPosition({
    double? lat,
    double? lng,
  }) async {
    if (hasValidCoords(lat, lng)) {
      return LatLng(lat!, lng!);
    }
    return await getCurrentLatLng() ?? _fallbackPosition;
  }

  static Future<PickedLocation?> fetchCurrentAddress() async {
    final coords = await getCurrentLatLng();
    if (coords == null) return null;

    try {
      final geocoding = GoogleMapsGeocoding(apiKey: googleMapsApiKey);
      final response = await geocoding.searchByLocation(
        Location(lat: coords.latitude, lng: coords.longitude),
      );
      if (response.results.isEmpty) return null;
      return fromGeocodingResult(response.results.first);
    } catch (_) {
      return null;
    }
  }

  /// Opens map at current/saved location with address loaded immediately.
  static Future<void> openPicker(
    BuildContext context, {
    double? lat,
    double? lng,
    bool autoFillIfEmpty = false,
    String? existingAddress,
    required void Function(PickedLocation picked) onPicked,
  }) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    PickedLocation? prefilled;
    if (autoFillIfEmpty && (existingAddress == null || existingAddress.isEmpty)) {
      prefilled = await fetchCurrentAddress();
    }

    final initial = await resolveInitialPosition(
      lat: prefilled?.lat ?? lat,
      lng: prefilled?.lng ?? lng,
    );

    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
    if (!context.mounted) return;

    if (prefilled != null) {
      onPicked(prefilled);
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (pickerContext) => MapLocationPicker(
          config: MapLocationPickerConfig(
            apiKey: googleMapsApiKey,
            initialPosition: initial,
            initialZoom: 16,
            myLocationButtonEnabled: true,
            myLocationEnabled: true,
            hasLocationPermission: true,
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
            ),
            onNext: (result) {
              if (result != null) {
                onPicked(fromGeocodingResult(result));
                Navigator.of(pickerContext).pop();
              }
            },
          ),
        ),
      ),
    );
  }
}
