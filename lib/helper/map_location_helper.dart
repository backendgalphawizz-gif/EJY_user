import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/data/repository/location_repo.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/address/map_location_picker_screen.dart';
import 'package:geocoding/geocoding.dart' as platform_geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_webapi/geocoding.dart';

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
  final List<String> types;

  const PickedLocation({
    required this.formattedAddress,
    required this.lat,
    required this.lng,
    this.state,
    this.city,
    this.area,
    this.pincode,
    this.types = const [],
  });

  PickedLocation copyWith({double? lat, double? lng}) {
    return PickedLocation(
      formattedAddress: formattedAddress,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      state: state,
      city: city,
      area: area,
      pincode: pincode,
      types: types,
    );
  }
}

/// One row of the address search suggestion list.
class PlaceSuggestion {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;
  final List<String> types;

  const PlaceSuggestion({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
    this.types = const [],
  });

  factory PlaceSuggestion.fromJson(Map<String, dynamic> json) {
    final formatting = json['structured_formatting'] is Map
        ? Map<String, dynamic>.from(json['structured_formatting'])
        : <String, dynamic>{};
    final description = json['description']?.toString() ?? '';
    return PlaceSuggestion(
      placeId: json['place_id']?.toString() ?? '',
      description: description,
      mainText: formatting['main_text']?.toString() ?? description,
      secondaryText: formatting['secondary_text']?.toString() ?? '',
      types: (json['types'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
    );
  }
}

class MapLocationHelper {
  MapLocationHelper._();

  static const String googleMapsApiKey =
      'AIzaSyDOKnbHXplvh0mDZ9yEIq-W9zp-VkoXmqQ';

  static const LatLng _fallbackPosition = LatLng(22.7196, 75.8577);
  static bool _pickerOpen = false;

  static LocationRepo get _repo => sl<LocationRepo>();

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

    for (final component in result.addressComponents) {
      final types = component.types;
      final name = component.longName.trim();
      if (name.isEmpty) continue;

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
    city ??= adminLevel3 ?? adminLevel2;

    return PickedLocation(
      formattedAddress: result.formattedAddress ?? '',
      lat: result.geometry.location.lat,
      lng: result.geometry.location.lng,
      state: state,
      city: city,
      area: area,
      pincode: pincode,
      types: result.types,
    );
  }

  static bool _isOk(ApiResponse response) {
    final res = response.response;
    return res != null &&
        res.statusCode == 200 &&
        res.data is Map &&
        res.data['status'] == 'OK';
  }

  /// Google Places autocomplete via the backend proxy.
  static Future<List<PlaceSuggestion>> searchPlaces(String query) async {
    final text = query.trim();
    if (text.isEmpty) return [];
    try {
      final response = await _repo.searchLocation(text);
      if (!_isOk(response)) return [];
      final predictions = response.response!.data['predictions'] as List?;
      return (predictions ?? [])
          .whereType<Map>()
          .map((p) => PlaceSuggestion.fromJson(Map<String, dynamic>.from(p)))
          .where((s) => s.placeId.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<PickedLocation?> placeDetails(String placeId) async {
    try {
      final response = await _repo.getPlaceDetails(placeId);
      if (!_isOk(response)) return null;
      final result = response.response!.data['result'];
      if (result is! Map) return null;
      return fromGeocodingResult(
        GeocodingResult.fromJson(Map<String, dynamic>.from(result)),
      );
    } catch (_) {
      return null;
    }
  }

  /// Address for the exact map point; backend first, device geocoder fallback.
  static Future<PickedLocation?> reverseGeocode(LatLng position) async {
    try {
      final response = await _repo.getAddressFromGeocode(position);
      if (_isOk(response)) {
        final results = (response.response!.data['results'] as List?)
                ?.whereType<Map>()
                .map((r) =>
                    GeocodingResult.fromJson(Map<String, dynamic>.from(r)))
                .toList() ??
            [];
        if (results.isNotEmpty) {
          final best = results.firstWhere(
            (r) => !r.types.contains('plus_code'),
            orElse: () => results.first,
          );
          return fromGeocodingResult(best)
              .copyWith(lat: position.latitude, lng: position.longitude);
        }
      }
    } catch (_) {}

    try {
      final result = await PlatformGeoCodingConfig.reverseGeocodePosition(
        position,
        googleMapsApiKey,
      );
      if (result == null) return null;
      return fromGeocodingResult(result)
          .copyWith(lat: position.latitude, lng: position.longitude);
    } catch (_) {
      return null;
    }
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
    final suggestions = await searchPlaces(address);
    if (suggestions.isNotEmpty) {
      final details = await placeDetails(suggestions.first.placeId);
      if (details != null && hasValidCoords(details.lat, details.lng)) {
        return LatLng(details.lat, details.lng);
      }
    }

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
    return reverseGeocode(coords);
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
          !hasValidCoords(lat, lng) &&
          (existingAddress == null || existingAddress.trim().isEmpty)) {
        initialLatLng = await getCurrentLatLng();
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

      final picked = await Navigator.push<PickedLocation>(
        context,
        MaterialPageRoute(
          builder: (_) => MapLocationPickerScreen(initialPosition: initial),
        ),
      );
      if (picked != null) onPicked(picked);
    } finally {
      _pickerOpen = false;
    }
  }
}
