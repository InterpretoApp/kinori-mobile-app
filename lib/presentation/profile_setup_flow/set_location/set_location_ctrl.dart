import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_kinori/core/utils/app_env.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/services/init_service.dart';
import '../../../core/utils/logger.dart';

class SetLocationCtrl extends GetxController {
  final selectedRadius = 0.obs;

  final addressController = TextEditingController();
  final addressFocusNode = FocusNode();

  GoogleMapController? mapController;

  final Rx<LatLng> currentLatLng =
      const LatLng(28.4595, 77.0266).obs;

  final RxSet<Marker> markers = <Marker>{}.obs;
  BitmapDescriptor? _markerIcon;

  // 👇 Autocomplete variables
  final RxList<Map<String, dynamic>> placePredictions = <Map<String, dynamic>>[].obs;
  final RxBool showPredictions = false.obs;
  final RxBool isLoadingPredictions = false.obs;

  final String _placesApiKey = AppEnv.googleMapsKeyAndroid;
  final Dio _dio = Dio();

  @override
  void onInit() {
    super.onInit();
    _loadMarkerIcon();
    _initLocation();
    _setupAddressListener();
  }

  void selectRadius(int index) {
    selectedRadius.value = index;
  }

  // 👇 Setup listener for address text field
  void _setupAddressListener() {
    addressController.addListener(() {
      final query = addressController.text.trim();
      if (query.isNotEmpty && query.length > 2) {
        showPredictions.value = true;
        _fetchPlacePredictions(query);
      } else {
        showPredictions.value = false;
        placePredictions.clear();
      }
    });

    // Listen to focus changes
    addressFocusNode.addListener(() {
      if (!addressFocusNode.hasFocus) {
        // Delay hiding to allow tap on predictions
        Future.delayed(const Duration(milliseconds: 200), () {
          showPredictions.value = false;
        });
      }
    });
  }

  // 👇 Fetch place predictions from Google Places API
  Future<void> _fetchPlacePredictions(String input) async {
    if (input.isEmpty) return;

    isLoadingPredictions.value = true;

    try {
      final url = 'https://maps.googleapis.com/maps/api/place/autocomplete/json';
      final response = await _dio.get(
        url,
        queryParameters: {
          'input': input,
          'key': _placesApiKey,
          'components': 'country:in', // Restrict to India, change as needed
          'types': 'geocode', // Only addresses
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'OK') {
          placePredictions.value = List<Map<String, dynamic>>.from(
            data['predictions'].map((prediction) => {
              'description': prediction['description'],
              'place_id': prediction['place_id'],
            }),
          );
        } else {
          placePredictions.clear();
        }
      }
    } catch (e) {
      print('Error fetching predictions: $e');
      placePredictions.clear();
    } finally {
      isLoadingPredictions.value = false;
    }
  }

  // 👇 Get place details and update location
  Future<void> selectPlace(String placeId, String description) async {
    try {
      showPredictions.value = false;
      addressController.text = description;
      addressFocusNode.unfocus();

      // Get place details to get coordinates
      final url = 'https://maps.googleapis.com/maps/api/place/details/json';
      final response = await _dio.get(
        url,
        queryParameters: {
          'place_id': placeId,
          'key': _placesApiKey,
          'fields': 'geometry',
        },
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
            mapController!.animateCamera(
              CameraUpdate.newLatLngZoom(currentLatLng.value, 15),
            );
          }
        }
      }
    } catch (e) {
      print('Error selecting place: $e');
    }
  }

  Future<void> _loadMarkerIcon() async {
    _markerIcon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(48, 48)),
      AppAssets.locationMarkerImg,
    );
  }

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

      final res = await app.userRepo.updateUser(
        userId: app.userModel.value.id,
        data: payload,
      );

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
