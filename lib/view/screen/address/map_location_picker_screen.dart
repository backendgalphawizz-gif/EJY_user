import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/helper/map_location_helper.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/button/custom_button.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Full-screen map with address search; pops with the confirmed [PickedLocation].
class MapLocationPickerScreen extends StatefulWidget {
  final LatLng initialPosition;

  const MapLocationPickerScreen({Key? key, required this.initialPosition})
      : super(key: key);

  @override
  State<MapLocationPickerScreen> createState() =>
      _MapLocationPickerScreenState();
}

class _MapLocationPickerScreenState extends State<MapLocationPickerScreen> {
  static const int _minSearchChars = 2;
  static const int _maxSuggestions = 12;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  GoogleMapController? _mapController;
  late LatLng _center;
  LatLng? _lockedTarget;

  PickedLocation? _picked;
  bool _resolvingAddress = false;
  bool _locating = false;
  int _geocodeSeq = 0;

  Timer? _debounce;
  List<PlaceSuggestion> _suggestions = [];
  bool _searching = false;
  int _searchSeq = 0;

  @override
  void initState() {
    super.initState();
    _center = widget.initialPosition;
    _lockedTarget = _center;
    _searchFocus.addListener(() => setState(() {}));
    _resolveAddress(_center);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _resolveAddress(LatLng position) async {
    final seq = ++_geocodeSeq;
    setState(() => _resolvingAddress = true);
    final result = await MapLocationHelper.reverseGeocode(position);
    if (!mounted || seq != _geocodeSeq) return;
    setState(() {
      _picked = result;
      _resolvingAddress = false;
    });
  }

  void _onCameraIdle() {
    final locked = _lockedTarget;
    if (locked != null &&
        Geolocator.distanceBetween(locked.latitude, locked.longitude,
                _center.latitude, _center.longitude) <
            15) {
      return;
    }
    _lockedTarget = null;
    _resolveAddress(_center);
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < _minSearchChars) {
      _searchSeq++;
      setState(() {
        _suggestions = [];
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => _runSearch(query),
    );
  }

  /// Short queries like "bhopal" are expanded so localities inside the city
  /// show up too, not only places whose name starts with the query.
  List<String> _buildQueries(String query) {
    final lower = query.toLowerCase();
    final queries = <String>[query];
    final city = _picked?.city?.trim();
    if (city != null &&
        city.isNotEmpty &&
        !lower.contains(city.toLowerCase())) {
      queries.add('$query, $city');
    }
    if (query.split(RegExp(r'\s+')).length <= 2) {
      queries.add('$query colony');
      if (queries.length < 3) queries.add('$query nagar');
    }
    return queries.take(3).toList();
  }

  Future<void> _runSearch(String query) async {
    final seq = ++_searchSeq;
    final results = await Future.wait(
      _buildQueries(query).map(MapLocationHelper.searchPlaces),
    );
    if (!mounted || seq != _searchSeq) return;

    final seen = <String>{};
    final merged = <PlaceSuggestion>[];
    for (final list in results) {
      for (final suggestion in list) {
        if (seen.add(suggestion.placeId)) merged.add(suggestion);
      }
    }
    setState(() {
      _suggestions = merged.take(_maxSuggestions).toList();
      _searching = false;
    });
  }

  double _zoomFor(List<String> types) {
    if (types.contains('administrative_area_level_1') ||
        types.contains('administrative_area_level_2')) {
      return 10;
    }
    if (types.contains('locality') ||
        types.contains('administrative_area_level_3')) {
      return 13;
    }
    if (types.contains('sublocality') ||
        types.contains('sublocality_level_1') ||
        types.contains('neighborhood') ||
        types.contains('postal_code')) {
      return 15;
    }
    return 17;
  }

  Future<void> _selectSuggestion(PlaceSuggestion suggestion) async {
    _debounce?.cancel();
    _searchSeq++;
    _searchFocus.unfocus();
    _searchController.text = suggestion.description;
    final seq = ++_geocodeSeq;
    setState(() {
      _suggestions = [];
      _searching = false;
      _resolvingAddress = true;
    });

    final details = await MapLocationHelper.placeDetails(suggestion.placeId);
    if (!mounted || seq != _geocodeSeq) return;

    if (details == null) {
      setState(() => _resolvingAddress = false);
      _showMessage('Could not load this place. Please try another one.');
      return;
    }

    final target = LatLng(details.lat, details.lng);
    _lockedTarget = target;
    _center = target;
    setState(() {
      _picked = details;
      _resolvingAddress = false;
    });
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: target, zoom: _zoomFor(details.types)),
      ),
    );
  }

  Future<void> _goToCurrentLocation() async {
    _searchFocus.unfocus();
    setState(() => _locating = true);
    final coords = await MapLocationHelper.getCurrentLatLng();
    if (!mounted) return;
    setState(() => _locating = false);
    if (coords == null) {
      _showMessage('Please turn on location and allow permission.');
      return;
    }
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(CameraPosition(target: coords, zoom: 17)),
    );
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchSeq++;
    _searchController.clear();
    setState(() {
      _suggestions = [];
      _searching = false;
    });
  }

  void _confirm() {
    final picked = _picked;
    if (picked == null || picked.formattedAddress.isEmpty) return;
    Navigator.of(context).pop(picked);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final showSuggestions = _searchFocus.hasFocus &&
        _searchController.text.trim().length >= _minSearchChars;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition:
                CameraPosition(target: widget.initialPosition, zoom: 16),
            onMapCreated: (controller) => _mapController = controller,
            onCameraMove: (position) => _center = position.target,
            onCameraIdle: _onCameraIdle,
            onTap: (_) => _searchFocus.unfocus(),
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            compassEnabled: false,
            mapToolbarEnabled: false,
          ),
          const IgnorePointer(
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 44),
                child: Icon(
                  Icons.location_on,
                  size: 48,
                  color: AppColors.brandPrimary,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Column(
                children: [
                  _buildSearchBar(context),
                  if (showSuggestions) _buildSuggestions(context),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLocateButton(context),
                _buildBottomCard(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Material(
      color: AppColors.surface(context),
      elevation: 3,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.textPrimary(context)),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              onChanged: _onSearchChanged,
              onSubmitted: (_) {
                if (_suggestions.isNotEmpty) {
                  _selectSuggestion(_suggestions.first);
                }
              },
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.words,
              keyboardType: TextInputType.streetAddress,
              style: AppTextStyles.bodyLarge
                  .copyWith(color: AppColors.textPrimary(context)),
              decoration: InputDecoration(
                hintText: 'Search area, street, landmark...',
                hintStyle: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textMuted(context)),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          if (_searching)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.brandPrimary,
                ),
              ),
            )
          else if (_searchController.text.isNotEmpty)
            IconButton(
              icon: Icon(Icons.close, color: AppColors.textSecondary(context)),
              onPressed: _clearSearch,
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Icon(Icons.search, color: AppColors.brandPrimary),
            ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxHeight = (media.size.height -
            media.viewInsets.bottom -
            media.padding.top -
            120)
        .clamp(120.0, 420.0);

    Widget content;
    if (_suggestions.isEmpty) {
      content = Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: Text(
          _searching ? 'Searching...' : 'No places found. Try another name.',
          style: AppTextStyles.bodyMedium
              .copyWith(color: AppColors.textSecondary(context)),
        ),
      );
    } else {
      content = ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: _suggestions.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: AppColors.outline(context)),
        itemBuilder: (context, index) =>
            _buildSuggestionTile(context, _suggestions[index]),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        boxShadow: AppColors.cardShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(type: MaterialType.transparency, child: content),
    );
  }

  Widget _buildSuggestionTile(BuildContext context, PlaceSuggestion item) {
    return InkWell(
      onTap: () => _selectSuggestion(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault,
          vertical: 12,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primarySoft(context),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on_outlined,
                size: 20,
                color: AppColors.brandPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.mainText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleSmall
                        .copyWith(color: AppColors.textPrimary(context)),
                  ),
                  if (item.secondaryText.isNotEmpty)
                    Text(
                      item.secondaryText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary(context)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocateButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        right: Dimensions.paddingSizeDefault,
        bottom: Dimensions.paddingSizeSmall,
      ),
      child: Material(
        color: AppColors.surface(context),
        elevation: 3,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: _locating ? null : _goToCurrentLocation,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: _locating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.brandPrimary,
                      ),
                    )
                  : const Icon(Icons.my_location,
                      color: AppColors.brandPrimary),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomCard(BuildContext context) {
    final address = _picked?.formattedAddress ?? '';
    final canConfirm = !_resolvingAddress && address.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        Dimensions.paddingSizeLarge,
        Dimensions.paddingSizeLarge,
        Dimensions.paddingSizeLarge,
        Dimensions.paddingSizeLarge + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, -2)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined,
                  color: AppColors.brandPrimary),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Expanded(
                child: Text(
                  _resolvingAddress
                      ? 'Fetching address...'
                      : address.isNotEmpty
                          ? address
                          : 'Address not found. Move the pin or search above.',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyLarge
                      .copyWith(color: AppColors.textPrimary(context)),
                ),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              buttonText: 'Confirm Location',
              backgroundColor: canConfirm
                  ? AppColors.brandPrimary
                  : AppColors.brandPrimary.withValues(alpha: 0.5),
              isLoading: _resolvingAddress,
              onTap: canConfirm ? _confirm : null,
            ),
          ),
        ],
      ),
    );
  }
}
