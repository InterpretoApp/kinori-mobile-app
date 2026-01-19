import 'dart:async';
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/string_constants.dart';
import '../../data/models/map_user_model.dart';

class HomeCtrl extends GetxController {
  RxInt selectedFilter = 0.obs;
  RxInt viewType = 0.obs; // 0 = List, 1 = Map

  late PageController pageController;

  GoogleMapController? mapController;

  final Rx<LatLng> currentLatLng = const LatLng(28.4595, 77.0266).obs;

  final RxSet<Marker> markers = <Marker>{}.obs;
  final RxBool isMapLoading = true.obs;

  BitmapDescriptor? _markerIcon;

  final RxList<MapUser> mapUsers = <MapUser>[].obs;
  final Rx<MapUser?> selectedUser = Rx<MapUser?>(null);
  final RxBool showUserCard = false.obs;

  final CardSwiperController swiperController = CardSwiperController();

  final RxList<MapUser> feedUsers = <MapUser>[].obs;

  final RxString selectedCategory = 'Same city'.obs;
  final RxDouble distanceKm = 10.0.obs;

  final List<String> filterOptions = [
    StrConst.homeSameCity.tr,
    StrConst.homeSameState.tr,
    StrConst.homeSameCountry.tr,
    StrConst.homeNewArrivals.tr,
    StrConst.homeTravelers.tr,
    StrConst.homePeopleNearbyNow.tr,
  ];


  @override
  void onInit() {
    pageController = PageController(initialPage: viewType.value);
    _loadFeedUsers();
    _initializeMap();
    super.onInit();
  }

  void _loadFeedUsers() {
    feedUsers.assignAll([
      MapUser(
        id: '1',
        name: 'Alina',
        age: 28,
        image: 'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e',
        latLng: const LatLng(28.4595, 77.0266),
      ),
      MapUser(
        id: '2',
        name: 'Sophia',
        age: 26,
        image: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2',
        latLng: const LatLng(28.4595, 78.0266),
      ),
      MapUser(
        id: '3',
        name: 'Emma',
        age: 24,
        image: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d',
        latLng: const LatLng(29.4595, 79.0266),
      ),
      MapUser(
        id: '1',
        name: 'Alina',
        age: 28,
        image: 'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e',
        latLng: const LatLng(28.4595, 77.0266),
      ),
      MapUser(
        id: '2',
        name: 'Sophia',
        age: 26,
        image: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2',
        latLng: const LatLng(28.4595, 78.0266),
      ),
      MapUser(
        id: '3',
        name: 'Emma',
        age: 24,
        image: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d',
        latLng: const LatLng(29.4595, 79.0266),
      ),
    ]);
  }

  /// Say Hi → swipe right → left
  void onTapUserHi() {
    swiperController.swipe(CardSwiperDirection.left);
  }

  /// Close → swipe left → right
  void onTapUserClose() {
    swiperController.swipe(CardSwiperDirection.right);
  }

  void applyFilters() {
    // TODO: API call or local filter logic
    Get.back();
  }

  Future<void> _initializeMap() async {
    await _loadMarkerIcon();   // ✅ wait for icon
    _loadMapUsers();           // ✅ load users
    await buildUserMarkers();  // ✅ wait for profile markers
    await _initLocation();     // optional: move camera
  }

  void changeView(int index) {
    hideUserCard();

    viewType.value = index;
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void onPageChanged(int index) {
    hideUserCard();
    viewType.value = index;
  }

  void resetToListView() {
    // Hide map card if visible
    showUserCard.value = false;
    selectedUser.value = null;

    // Reset view type
    viewType.value = 0;

    // Sync page controller
    if (pageController.hasClients) {
      pageController.jumpToPage(0);
    }
  }


  void _loadMapUsers() {
    mapUsers.assignAll([
      MapUser(
        id: '1',
        name: 'Alina',
        age: 28,
        image: 'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e',
        latLng: const LatLng(28.4595, 77.0266),
      ),
      MapUser(
        id: '2',
        name: 'Sophia',
        age: 26,
        image: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2',
        latLng: const LatLng(28.4595, 78.0266),
      ),
    ]);
  }


  Future<void> _initLocation() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      await Geolocator.requestPermission();
    }

    final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);

    currentLatLng.value = LatLng(position.latitude, position.longitude);
    //updateMarker();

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

  Future<void> _loadMarkerIcon() async {
    _markerIcon = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(30, 30)),
      AppAssets.locationMarkerImg,
    );
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    isMapLoading.value = false;
  }

  void recenter() {
    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentLatLng.value, 13),
    );
  }

  Future<BitmapDescriptor> createProfileMarkerWithPin({
    required String profileImageUrl,
  }) async {
    const double markerSize = 120;

    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final size = const Size(markerSize, markerSize);

    // ---- Load marker background (PNG)
    final markerImage = await _loadUiImage(AppAssets.locationMarkerImg);

    // Draw marker background
    canvas.drawImageRect(
      markerImage,
      Rect.fromLTWH(0, 0, markerImage.width.toDouble(), markerImage.height.toDouble()),
      Rect.fromLTWH(0, 0, markerSize, markerSize),
      Paint()..isAntiAlias = true,
    );

    // ---- Load profile image
    final profileImage = await _loadNetworkImage(profileImageUrl);

    // ---- Inner circle position (tuned for your marker)
    final Offset imageCenter = Offset(markerSize / 2, markerSize * 0.42);
    const double imageRadius = 33;

    // ---- Clip profile image to circle
    final clipPath = Path()
      ..addOval(
        Rect.fromCircle(center: imageCenter, radius: imageRadius),
      );

    canvas.save();
    canvas.clipPath(clipPath);

    paintImage(
      canvas: canvas,
      rect: Rect.fromCircle(center: imageCenter, radius: imageRadius),
      image: profileImage,
      fit: BoxFit.cover,
    );

    canvas.restore();

    // ---- Export bitmap
    final picture = recorder.endRecording();
    final img = await picture.toImage(
      markerSize.toInt(),
      markerSize.toInt(),
    );

    final byteData = await img.toByteData(format: ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(
      byteData!.buffer.asUint8List(),
    );
  }

  Future<ui.Image> _loadUiImage(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    final codec = await instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  Future<ui.Image> _loadNetworkImage(String url) async {
    final completer = Completer<ImageInfo>();
    final stream = NetworkImage(url).resolve(const ImageConfiguration());

    stream.addListener(
      ImageStreamListener((info, _) => completer.complete(info)),
    );

    return (await completer.future).image;
  }



  /*Future<BitmapDescriptor> createProfileMarker(String imageUrl) async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    const size = Size(120, 120);

    final center = const Offset(60, 60);
    const outerRadius = 60.0;
    const innerRadius = 48.0; // image radius

    // ---- Outer white circle (border)
    final borderPaint = Paint()
      ..color = Colors.white
      ..isAntiAlias = true;

    canvas.drawCircle(center, outerRadius, borderPaint);

    // ---- Load image
    final imageProvider = NetworkImage(imageUrl);
    final imageStream = imageProvider.resolve(ImageConfiguration.empty);
    final completer = Completer<ImageInfo>();

    imageStream.addListener(
      ImageStreamListener((info, _) => completer.complete(info)),
    );

    final imageInfo = await completer.future;

    // ---- Clip image to circle
    final clipPath = Path()
      ..addOval(
        Rect.fromCircle(center: center, radius: innerRadius),
      );

    canvas.save();
    canvas.clipPath(clipPath);

    paintImage(
      canvas: canvas,
      rect: Rect.fromCircle(center: center, radius: innerRadius),
      image: imageInfo.image,
      fit: BoxFit.cover,
    );

    canvas.restore();

    // ---- Convert to bitmap
    final picture = recorder.endRecording();
    final img = await picture.toImage(
      size.width.toInt(),
      size.height.toInt(),
    );

    final byteData =
    await img.toByteData(format: ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(
      byteData!.buffer.asUint8List(),
    );
  }*/


  Future<void> buildUserMarkers() async {
    markers.clear();

    for (final user in mapUsers) {
      final icon = await createProfileMarkerWithPin(profileImageUrl:user.image);

      markers.add(
        Marker(
          markerId: MarkerId(user.id),
          position: user.latLng,
          icon: icon,
          anchor: const Offset(0.5, 0.5),
          onTap: () {
            selectedUser.value = user;
            showUserCard.value = true;
          },
        ),
      );
    }
  }

  void hideUserCard() {
    showUserCard.value = false;
    selectedUser.value = null;
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}

