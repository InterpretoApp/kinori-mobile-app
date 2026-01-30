import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/utils/app_env.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/services/init_service.dart';
import '../../../core/utils/logger.dart';

class SetLocationCtrl extends GetxController {
  final selectedRadius = 0.obs;

  final addressController = TextEditingController();
  final addressText = ''.obs;
  final addressFocusNode = FocusNode();

  GoogleMapController? mapController;

  final Rx<LatLng> currentLatLng = const LatLng(40.7128, -74.0060).obs;

  final RxSet<Marker> markers = <Marker>{}.obs;
  BitmapDescriptor? _markerIcon;

  // 👇 Autocomplete variables for custom implementation
  final RxList<Map<String, dynamic>> placePredictions = <Map<String, dynamic>>[].obs;
  final RxBool isLoadingPredictions = false.obs;
  final RxBool isMapLoading = true.obs;

  final String _placesApiKey = AppEnv.googlePlaceApiKey;
  final Dio _dio = Dio();

  @override
  void onInit() {
    super.onInit();
    // _loadMarkerIcon();
    // _initLocation();
    _initializeController();
  }

  Future<void> _initializeController() async {
    // Load marker icon FIRST
    await _loadMarkerIcon();

    // Prefill from user if available
    if (app.userModel.value.address.isNotEmpty &&
        app.userModel.value.lat != 0 &&
        app.userModel.value.long != 0) {
      _hydrateFromUserModel();
    } else {
      _initLocation(); // fallback to GPS
    }
  }

  void _hydrateFromUserModel() {
    final user = app.userModel.value;

    if (user.address.isEmpty || user.lat == 0 || user.long == 0) {
      return;
    }

    // Set address text
    addressController.text = user.address;
    addressText.value = user.address;

    logger.w('Hydrating location from user model: ${user.address}, (${user.lat}, ${user.long})');

    // Set LatLng
    currentLatLng.value = LatLng(user.lat, user.long);

    // Set radius
    selectedRadius.value = _radiusIndexFromValue(user.preferredRadius);

    // Update marker
    updateMarker();

    // Move camera
    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(currentLatLng.value, 14),
      );
    }

    // Map loading done
    isMapLoading.value = false;
  }

  int _radiusIndexFromValue(int? radius) {
    switch (radius) {
      case 1:
        return 0; // 5 miles
      case 2:
        return 1; // 10 miles
      case 3:
        return 2; // 15 miles
      case 4:
        return 3; // city wide
      default:
        return 0;
    }
  }

  void selectRadius(int index) {
    selectedRadius.value = index;
  }

  // 👇 Get place details and update location
  Future<void> selectPlace(String placeId, String description) async {
    try {
      addressController.text = description;
      addressText.value = description;
      addressFocusNode.unfocus();

      // Get place details to get coordinates
      final url = 'https://maps.googleapis.com/maps/api/place/details/json';
      final response = await _dio.get(
        url,
        queryParameters: {'place_id': placeId, 'key': _placesApiKey, 'fields': 'geometry'},
        options: Options(headers: {'X-Android-Package': 'com.kinori.app', 'X-Ios-Bundle-Id': 'com.kinori.app'}),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'OK') {
          final location = data['result']['geometry']['location'];
          final lat = location['lat'];
          final lng = location['lng'];

          currentLatLng.value = LatLng(lat, lng);
          updateMarker();

          // Move camera to selected location
          if (mapController != null) {
            mapController!.animateCamera(CameraUpdate.newLatLngZoom(currentLatLng.value, 15));
          }
        }
      }
    } catch (e) {
      print('Error selecting place: $e');
    }
  }

  // 👇 Update location directly from search result with coordinates
  void updateLocationFromSearch(double lat, double lng, String description) {
    addressController.text = description;
    addressText.value = description;
    addressFocusNode.unfocus();

    currentLatLng.value = LatLng(lat, lng);
    updateMarker();

    // Move camera to selected location
    if (mapController != null) {
      mapController!.animateCamera(CameraUpdate.newLatLngZoom(currentLatLng.value, 15));
    }
  }

  // 👇 Search places using Google Places Autocomplete API
  Future<void> searchPlaces(String query) async {
    if (query.isEmpty || query.length < 3) {
      placePredictions.clear();
      return;
    }

    isLoadingPredictions.value = true;

    try {
      logger.d('Searching places for: $query');
      logger.d('Using API key: ${_placesApiKey.substring(0, 10)}...');

      final response = await _dio.get(
        'https://maps.googleapis.com/maps/api/place/autocomplete/json',
        queryParameters: {
          'input': query,
          'key': _placesApiKey,
          //'components': 'country:in',
          'types': 'geocode|establishment',
        },
      );

      logger.d('API Response status: ${response.statusCode}');
      logger.d('API Response data: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        final status = data['status'];

        if (status == 'OK') {
          final predictions = data['predictions'] as List;
          placePredictions.value = predictions
              .map<Map<String, dynamic>>(
                (p) => {'description': p['description'] ?? '', 'place_id': p['place_id'] ?? ''},
              )
              .toList();
          logger.d('Found ${placePredictions.length} predictions');
        } else if (status == 'ZERO_RESULTS') {
          placePredictions.clear();
          logger.d('No results found');
        } else {
          logger.e('API Error: $status - ${data['error_message'] ?? 'Unknown'}');
          placePredictions.clear();
        }
      }
    } catch (e) {
      logger.e('Error searching places: $e');
      placePredictions.clear();
    } finally {
      isLoadingPredictions.value = false;
    }
  }

  Future<void> _loadMarkerIcon() async {
    _markerIcon = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(30, 30)),
      AppAssets.locationMarkerImg,
    );
  }

  Future<void> _initLocation() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      await Geolocator.requestPermission();
    }

    final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);

    currentLatLng.value = LatLng(position.latitude, position.longitude);
    updateMarker();
    getAddressFromLatLng();

    if (mapController != null) {
      mapController!.animateCamera(CameraUpdate.newLatLngZoom(currentLatLng.value, 14));
    }
  }

  void recenterMap() {
    if (mapController != null) {
      mapController!.animateCamera(CameraUpdate.newLatLngZoom(currentLatLng.value, 14));
    }
  }

  void updateMarker() {
    if (_markerIcon == null) return;

    markers.clear();
    markers.add(
      Marker(
        markerId: const MarkerId("current"),
        position: currentLatLng.value,
        icon: _markerIcon!,
        anchor: const Offset(0.5, 1),
      ),
    );
  }

  Future<void> getAddressFromLatLng() async {
    try {
      final placemarks = await placemarkFromCoordinates(currentLatLng.value.latitude, currentLatLng.value.longitude);

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final address = '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
        addressController.text = address;
        addressText.value = address;
      }
    } catch (e) {
      print('Error getting address: $e');
    }
  }

  int get preferredRadius {
    switch (selectedRadius.value) {
      case 0:
        return 1; // 5 mile
      case 1:
        return 2; // 10 mile
      case 2:
        return 3; // 15 mile
      case 3:
        return 4; // city wide
      default:
        return 1;
    }
  }

  Future<void> submitLocation() async {
    CustomLoaderMessage.showLoader(false);
    try {
      // Basic validation
      if (addressController.text.trim().isEmpty) {
        throw 'Please select address';
      }

      final lat = currentLatLng.value.latitude;
      final lng = currentLatLng.value.longitude;

      final payload = {
        'address': addressController.text.trim(),
        'lat': lat,
        'long': lng,
        'preferred_radius': preferredRadius,
      };

      logger.i('Update user payload: $payload');

      final res = await app.userRepo.updateUser(userId: app.userModel.value.id, data: payload);

      if (!res.isSuccess) {
        CustomLoaderMessage.hideLoader();
        throw res.message;
      }

      // Refresh user data
      await app.getUserDetails();
      CustomLoaderMessage.hideLoader();

      logger.i('User location updated successfully');
    } catch (e, stackTrace) {
      CustomLoaderMessage.hideLoader();
      logger.e('Submit location error: $e', stackTrace);
      rethrow;
    }
  }

  @override
  void onClose() {
    addressController.dispose();
    addressFocusNode.dispose();
    mapController?.dispose();
    _dio.close();
    super.onClose();
  }
}

/*
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_kinori/core/utils/app_env.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';

class SetLocationCtrl extends GetxController {
  final selectedRadius = 0.obs;

  final addressController = TextEditingController();
  final addressFocusNode = FocusNode();

  GoogleMapController? mapController;

  final Rx<LatLng> currentLatLng =
      const LatLng(28.4595, 77.0266).obs; // fallback Gurgaon

  final RxSet<Marker> markers = <Marker>{}.obs;
  BitmapDescriptor? _markerIcon;

  final RxList<Map<String, dynamic>> placePredictions = <Map<String, dynamic>>[].obs;
  final RxBool showPredictions = false.obs;

  final String _placesApiKey = AppEnv.googleMapsKeyAndroid;

  @override
  void onInit() {
    super.onInit();
    _loadMarkerIcon();
    _initLocation();
  }

  void selectRadius(int index) {
    selectedRadius.value = index;
  }


  Future<void> _loadMarkerIcon() async {
    _markerIcon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(48, 48)),
      AppAssets.locationMarkerImg, // PNG path
    );
  }

  /// 🔹 Location permission + fetch
  Future<void> _initLocation() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      await Geolocator.requestPermission();
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    currentLatLng.value = LatLng(position.latitude, position.longitude);
    updateMarker();
    getAddressFromLatLng();

    // 👇 Animate camera to the location
    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(currentLatLng.value, 14),
      );
    }
  }

  void recenterMap() {
    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(currentLatLng.value, 14),
      );
    }
  }

  /// 🔹 Marker using asset
  void updateMarker() {
    if (_markerIcon == null) return; // safety

    markers.clear();
    markers.add(
      Marker(
        markerId: const MarkerId("current"),
        position: currentLatLng.value,
        icon: _markerIcon!,
        anchor: const Offset(0.5, 1), // 👈 bottom center like image
      ),
    );
  }

  /// 🔹 Reverse geocode
  Future<void> getAddressFromLatLng() async {
    try {
      final placemarks = await placemarkFromCoordinates(
        currentLatLng.value.latitude,
        currentLatLng.value.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        addressController.text =
        '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
      }
    } catch (e) {
      print('Error getting address: $e');
    }
  }



}
*/
