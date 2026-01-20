import 'dart:async';
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_kinori/domain/repositories/home_repo.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/constants/api_response_constants.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/string_constants.dart';
import '../../core/services/init_service.dart';
import '../../core/utils/logger.dart';
import '../../data/models/home_feed_model.dart';
import '../../data/models/map_user_model.dart';


import 'dart:ui' as ui;

import '../utils/custom_toast_and_loader_component.dart';
import '../utils/toast_view.dart';


class HomeCtrl extends GetxController {
  final HomeRepo homeRepo;

  HomeCtrl(this.homeRepo);

  RxInt selectedFilter = 0.obs;
  RxInt viewType = 0.obs;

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

  final RxList<HomeFeedModel> feedUsers = <HomeFeedModel>[].obs;
  final RxBool isFeedLoading = false.obs;
  final RxBool hasMoreUsers = true.obs;
  final RxInt currentSkip = 0.obs;
  final int pageLimit = 10;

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
    _initializeMap();
    _loadFeedUsers();
    super.onInit();
  }

  void onFilterChanged(int index) {
    if (index == 4) {
      CustomToastMessage.showToast(
        'Travelers filter is under development',
        ToastType.info,
      );
      return;
    }

    if (index == 5) {
      CustomToastMessage.showToast(
        'People nearby now is under development',
        ToastType.info,
      );
      return;
    }

    selectedFilter.value = index;
    currentSkip.value = 0;
    hasMoreUsers.value = true;
    feedUsers.clear();
    _loadFeedUsers();
  }

  Future<void> _loadFeedUsers({bool isPagination = false}) async {
    if (isFeedLoading.value || (!hasMoreUsers.value && isPagination)) return;

    try {
      isFeedLoading.value = true;

      final queryParams = <String, dynamic>{
        'view': 'list',
        'skip': currentSkip.value,
        'limit': pageLimit,
      };

      switch (selectedFilter.value) {
        case 0:
          if (app.userModel.value.addresses.isNotEmpty) {
            queryParams['city_id'] = app.userModel.value.addresses.first.cityId;
          }
          break;
        case 1:
          if (app.userModel.value.addresses.isNotEmpty) {
            queryParams['state_id'] = app.userModel.value.addresses.first.stateId;
          }
          break;
        case 2:
          if (app.userModel.value.addresses.isNotEmpty) {
            queryParams['country_id'] = app.userModel.value.addresses.first.countryId;
          }
          break;
        case 3:
          queryParams['is_new_here'] = 1;
          break;
      }

      final ApiResponse response = await homeRepo.getFeedListApi(
        queryParams: queryParams,
      );

      if (response.isSuccess && response.data != null) {
        if (response.data is List) {
          final List<dynamic> usersList = response.data as List;
          final List<HomeFeedModel> newUsers = usersList
              .map((json) => HomeFeedModel.fromJson(json))
              .where((user) => user.fName.isNotEmpty && user.age > 0)
              .toList();

          if (newUsers.isEmpty) {
            hasMoreUsers.value = false;
          } else {
            if (isPagination) {
              feedUsers.addAll(newUsers);
            } else {
              feedUsers.value = newUsers;
            }
            currentSkip.value += newUsers.length;

            if (newUsers.length < pageLimit) {
              hasMoreUsers.value = false;
            }
          }
        } else {
          CustomToastMessage.showToast(
            'Invalid response format',
            ToastType.error,
          );
        }
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      logger.e('Error loading feed users: $e');
      CustomToastMessage.showToast(
        'Failed to load users',
        ToastType.error,
      );
    } finally {
      isFeedLoading.value = false;
    }
  }

  void onCardSwiped(int previousIndex, int? currentIndex, CardSwiperDirection direction) {
    if (currentIndex == null) {
      if (!hasMoreUsers.value) {
        _showNoMoreUsersToast();
      }
      return;
    }

    if (feedUsers.length - currentIndex <= 2 && hasMoreUsers.value) {
      _loadFeedUsers(isPagination: true);
    }

    if (currentIndex == feedUsers.length - 1 && !hasMoreUsers.value) {
      Future.delayed(const Duration(milliseconds: 500), () {
        _showNoMoreUsersToast();
      });
    }
  }

  void _showNoMoreUsersToast() {
    String filterName = _getFilterName();
    CustomToastMessage.showToast(
      filterName.isEmpty ? 'No more users available' : 'No more users in $filterName',
      ToastType.info,
    );
  }

  String _getFilterName() {
    switch (selectedFilter.value) {
      case 0:
        return 'same city';
      case 1:
        return 'same state';
      case 2:
        return 'same country';
      case 3:
        return 'new arrivals';
      default:
        return '';
    }
  }

  void onTapUserHi() {
    if (feedUsers.length > 1 || hasMoreUsers.value) {
      swiperController.swipe(CardSwiperDirection.left);
    } else {
      _showNoMoreUsersToast();
    }
  }

  void onTapUserClose() {
    if (feedUsers.length > 1 || hasMoreUsers.value) {
      swiperController.swipe(CardSwiperDirection.right);
    } else {
      _showNoMoreUsersToast();
    }
  }

  void applyFilters() {
    Get.back();
  }

  Future<void> _initializeMap() async {
    await _loadMarkerIcon();
    _loadMapUsers();
    await buildUserMarkers();
    await _initLocation();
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
    showUserCard.value = false;
    selectedUser.value = null;

    viewType.value = 0;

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
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      await Geolocator.requestPermission();
    }

    final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    currentLatLng.value = LatLng(position.latitude, position.longitude);

    if (mapController != null) {
      mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(currentLatLng.value, 14));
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

    final markerImage = await _loadUiImage(AppAssets.locationMarkerImg);

    canvas.drawImageRect(
      markerImage,
      Rect.fromLTWH(
          0, 0, markerImage.width.toDouble(), markerImage.height.toDouble()),
      Rect.fromLTWH(0, 0, markerSize, markerSize),
      Paint()..isAntiAlias = true,
    );

    final profileImage = await _loadNetworkImage(profileImageUrl);

    final Offset imageCenter = Offset(markerSize / 2, markerSize * 0.42);
    const double imageRadius = 33;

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

  Future<void> buildUserMarkers() async {
    markers.clear();

    for (final user in mapUsers) {
      final icon =
      await createProfileMarkerWithPin(profileImageUrl: user.image);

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