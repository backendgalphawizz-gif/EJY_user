import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart' as platform_geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_webapi/geocoding.dart';
import 'package:map_location_picker/map_location_picker.dart';

import 'platform_geocoding_config.dart';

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
      'AIzaSyDOKnbHXplvh0mDZ9yEIq-W9zp-VkoXmqQ';

  static const LatLng _fallbackPosition = LatLng(22.7196, 75.8577);
  static bool _pickerOpen = false;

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
      } else if (types.contains('locality') || types.contains('postal_town')) {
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

  static Future<LatLng?> geocodeAddress(String address) async {
    try {
      final geocoding = GoogleMapsGeocoding(apiKey: googleMapsApiKey);
      final response =
          await geocoding.searchByAddress(address, region: 'in');
      if (!response.isDenied &&
          !response.isInvalid &&
          response.results.isNotEmpty) {
        final location = response.results.first.geometry?.location;
        if (location != null) {
          return LatLng(location.lat, location.lng);
        }
      }
    } catch (_) {}

    try {
      final locations = await platform_geocoding.locationFromAddress(address);
      if (locations.isNotEmpty) {
        return LatLng(locations.first.latitude, locations.first.longitude);
      }
    } catch (_) {}

    return null;
  }

  /// Saved coords first; otherwise geocode saved address; then GPS; then fallback.
  static Future<LatLng> resolveInitialPosition({
    double? lat,
    double? lng,
    String? existingAddress,
  }) async {
    if (hasValidCoords(lat, lng)) {
      return LatLng(lat!, lng!);
    }
    final address = existingAddress?.trim();
    if (address != null && address.isNotEmpty) {
      final fromAddress = await geocodeAddress(address);
      if (fromAddress != null) return fromAddress;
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
        language: 'en',
      );
      if (!response.isDenied &&
          !response.isInvalid &&
          response.results.isNotEmpty) {
        return fromGeocodingResult(response.results.first);
      }
    } catch (_) {}

    try {
      final result = await PlatformGeoCodingConfig.reverseGeocodePosition(
        coords,
        googleMapsApiKey,
      );
      if (result == null) return null;
      return fromGeocodingResult(result);
    } catch (_) {
      return null;
    }
  }

  /// Opens map at saved coords / saved address / GPS / fallback.
  static Future<void> openPicker(
    BuildContext context, {
    double? lat,
    double? lng,
    bool autoFillIfEmpty = false,
    String? existingAddress,
    required void Function(PickedLocation picked) onPicked,
  }) async {
    if (_pickerOpen || !context.mounted) return;
    _pickerOpen = true;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      LatLng? initialLatLng;
      if (autoFillIfEmpty &&
          (existingAddress == null || existingAddress.trim().isEmpty)) {
        final prefilled = await fetchCurrentAddress();
        initialLatLng = prefilled != null
            ? LatLng(prefilled.lat, prefilled.lng)
            : null;
      }

      final initial = initialLatLng ??
          await resolveInitialPosition(
            lat: lat,
            lng: lng,
            existingAddress: existingAddress,
          );

      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (!context.mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (pickerContext) => MapLocationPicker(
            geoCodingConfig:
                PlatformGeoCodingConfig(apiKey: googleMapsApiKey),
            config: MapLocationPickerConfig(
              apiKey: googleMapsApiKey,
              initialPosition: initial,
              initialZoom: 16,
              myLocationButtonEnabled: false,
              myLocationEnabled: false,
              hasLocationPermission: false,
              locationButton: const SizedBox.shrink(),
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
    } finally {
      _pickerOpen = false;
    }
  }
}
