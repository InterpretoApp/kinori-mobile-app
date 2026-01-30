import 'dart:async';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/domain/repositories/home_repo.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/constants/api_response_constants.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/string_constants.dart';
import '../../core/services/init_service.dart';
import '../../core/utils/logger.dart';
import '../../data/models/home_feed_model.dart';
import '../../data/models/map_user_model.dart';
import '../utils/custom_toast_and_loader_component.dart';
import '../utils/toast_view.dart';

class HomeCtrl extends GetxController {
  final HomeRepo homeRepo;

  HomeCtrl(this.homeRepo);

  RxInt selectedFilter = 0.obs;
  RxInt viewType = 0.obs;
  RxInt currentCardIndex = 0.obs;

  late PageController pageController;

  GoogleMapController? mapController;

  final Rx<LatLng> currentLatLng = const LatLng(28.4595, 77.0266).obs;

  final RxSet<Marker> markers = <Marker>{}.obs;
  final RxBool isMapLoading = true.obs;

  BitmapDescriptor? _markerIcon;

  final RxList<MapUser> mapUsers = <MapUser>[].obs;
  final Rx<MapUser?> selectedUser = Rx<MapUser?>(null);
  final RxBool showUserCard = false.obs;
  final Rx<String?> selectedMarkerId = Rx<String?>(null);

  final CardSwiperController swiperController = CardSwiperController();

  final RxList<HomeFeedModel> feedUsers = <HomeFeedModel>[].obs;
  final RxBool isFeedLoading = false.obs;
  final RxBool hasMoreUsers = true.obs;
  final RxInt currentSkip = 0.obs;
  final int pageLimit = 10;

  final RxString selectedCategory = 'Same city'.obs;
  final RxDouble distanceKm = 10.0.obs;

  final RxBool isRejectingUser = false.obs;

  // Flag to track programmatic swipes
  final RxBool isProgrammaticSwipe = false.obs;
  final RxString pendingRemovalUserId = ''.obs;

  // Background loading flag
  final RxBool isLoadingInBackground = false.obs;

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
    distanceKm.value = getDefaultRadius(selectedFilter.value);
    _initializeMap();
    _loadUsers();
    super.onInit();
  }

  @override
  void onClose() {
    pageController.dispose();
    mapController?.dispose();
    super.onClose();
  }

  Map<int, Map<String, double>> get filterRadiusConfig => {
    0: {'default': 25.0, 'min': 1.0, 'max': 50.0},
    1: {'default': 300.0, 'min': 50.0, 'max': 500.0},
    2: {'default': 1500.0, 'min': 500.0, 'max': 3000.0},
  };

  double getDefaultRadius(int filterIndex) {
    return filterRadiusConfig[filterIndex]?['default'] ?? 10.0;
  }

  double getMinRadius(int filterIndex) {
    return filterRadiusConfig[filterIndex]?['min'] ?? 1.0;
  }

  double getMaxRadius(int filterIndex) {
    return filterRadiusConfig[filterIndex]?['max'] ?? 50.0;
  }

  void onFilterChanged(int index) {
    if (index == 4) {
      CustomToastMessage.showToast(
        StrConst.homeTravelersUnderDev.tr,
        ToastType.info,
      );
      return;
    }

    if (index == 5) {
      CustomToastMessage.showToast(
        StrConst.homePeopleNearbyUnderDev.tr,
        ToastType.info,
      );
      return;
    }

    selectedFilter.value = index;
    selectedCategory.value = filterOptions[index];
    distanceKm.value = getDefaultRadius(index);

    _reloadAllUsers();
  }

  void changeView(int index) {
    hideUserCard();

    viewType.value = index;
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );

    if (index == 1) {
      Future.delayed(const Duration(milliseconds: 500), () {
        _syncMapWithCurrentCard();
      });
    }
  }

  void onPageChanged(int index) {
    hideUserCard();
    viewType.value = index;

    if (index == 1) {
      Future.delayed(const Duration(milliseconds: 500), () {
        _syncMapWithCurrentCard();
      });
    }
  }

  void resetToListView() {
    showUserCard.value = false;
    selectedUser.value = null;
    selectedMarkerId.value = null;
    viewType.value = 0;

    if (pageController.hasClients) {
      pageController.jumpToPage(0);
    }
  }

  void applyFilters() {
    Get.back();
    _reloadAllUsers();
  }

  void recenter() {
    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentLatLng.value, 13),
    );
  }

  void hideUserCard() async {
    showUserCard.value = false;
    selectedUser.value = null;
    selectedMarkerId.value = null;

    final updatedMarkers = <Marker>{};

    for (final user in mapUsers) {
      final icon = await _createProfileMarker(
        profileImageUrl: user.image,
        isSelected: false,
      );

      updatedMarkers.add(
        Marker(
          markerId: MarkerId(user.id),
          position: user.latLng,
          icon: icon,
          anchor: const Offset(0.5, 1.0),
          consumeTapEvents: true,
          onTap: () => _onMarkerTapped(user),
        ),
      );
    }

    markers.value = updatedMarkers;
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;

    Future.delayed(const Duration(milliseconds: 500), () {
      isMapLoading.value = false;
    });
  }

  bool onCardSwiped(
      int previousIndex, int? currentIndex, CardSwiperDirection direction) {
    if (currentIndex != null) {
      currentCardIndex.value = currentIndex;
    }

    // Handle programmatic swipe (from button press)
    if (isProgrammaticSwipe.value && pendingRemovalUserId.value.isNotEmpty) {
      final userId = pendingRemovalUserId.value;

      // Remove from map
      mapUsers.removeWhere((user) => user.id == userId);
      markers.removeWhere((marker) => marker.markerId.value == userId);

      // Reset flags
      isProgrammaticSwipe.value = false;
      pendingRemovalUserId.value = '';

      // Load more users in background if running low
      if (currentIndex != null && feedUsers.length - currentIndex <= 3 && hasMoreUsers.value) {
        _loadUsers(isPagination: true, silent: true);
      }

      return true;
    }

    if (currentIndex == null) {
      if (!hasMoreUsers.value) {
        _showNoMoreUsersToast();
      }
      return false;
    }

    if (feedUsers.length - currentIndex <= 2 && hasMoreUsers.value) {
      _loadUsers(isPagination: true, silent: true);
    }

    if (currentIndex == feedUsers.length - 1 && !hasMoreUsers.value) {
      Future.delayed(const Duration(milliseconds: 500), () {
        _showNoMoreUsersToast();
      });
    }

    return true;
  }

  Future<void> onTapUserHi() async {
    if (feedUsers.isEmpty || isRejectingUser.value) return;

    try {
      isRejectingUser.value = true;

      final currentUser = feedUsers[currentCardIndex.value].id;
      final currentUserName = feedUsers[currentCardIndex.value].fName;

      final messageData = {
        'receiver_id': currentUser,
        'content': 'Hello user $currentUserName',
        'message_type': 1,
      };

      final response = await homeRepo.sendMessageApi(data: messageData);

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );

        // Trigger swipe animation to the right (like approval)
        await _removeCurrentCardWithAnimation(CardSwiperDirection.right);
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      logger.e('Error sending message: $e');
      CustomToastMessage.showToast(
        'Failed to send message',
        ToastType.error,
      );
    } finally {
      isRejectingUser.value = false;
    }
  }

  Future<void> onTapUserClose() async {
    if (feedUsers.isEmpty || isRejectingUser.value) return;

    try {
      isRejectingUser.value = true;

      final currentUser = feedUsers[currentCardIndex.value];

      final response = await homeRepo.rejectUserApi(
        targetUserId: currentUser.id,
      );

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );

        // Trigger swipe animation to the left (like rejection)
        await _removeCurrentCardWithAnimation(CardSwiperDirection.left);
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      logger.e('Error rejecting user: $e');
      CustomToastMessage.showToast(
        'Failed to reject user',
        ToastType.error,
      );
    } finally {
      isRejectingUser.value = false;
    }
  }

  /// Smoothly removes current card with swipe animation
  Future<void> _removeCurrentCardWithAnimation(CardSwiperDirection direction) async {
    if (feedUsers.isEmpty) return;

    // Store current user info
    final currentIndex = currentCardIndex.value;
    if (currentIndex >= feedUsers.length) return;

    final userId = feedUsers[currentIndex].id.toString();

    // Set flags for programmatic swipe
    isProgrammaticSwipe.value = true;
    pendingRemovalUserId.value = userId;

    // Trigger the swipe animation
    // The onCardSwiped callback will handle the actual removal
    swiperController.swipe(direction);

    // Check if list is empty after swipe
    Future.delayed(const Duration(milliseconds: 600), () {
      if (feedUsers.isEmpty && !hasMoreUsers.value) {
        _showNoMoreUsersToast();
      }
    });
  }

  Future<void> buildUserMarkers() async {
    logger.d('Building markers for ${mapUsers.length} users');

    markers.clear();

    for (final user in mapUsers) {
      final icon = await _createProfileMarker(
        profileImageUrl: user.image,
        isSelected: false,
      );

      markers.add(
        Marker(
          markerId: MarkerId(user.id),
          position: user.latLng,
          icon: icon,
          anchor: const Offset(0.5, 1.0),
          consumeTapEvents: true,
          onTap: () => _onMarkerTapped(user),
        ),
      );
    }

    markers.refresh();
    logger.d('Markers shown: ${markers.length}');
  }

  Future<BitmapDescriptor> _createProfileMarker({
    required String profileImageUrl,
    required bool isSelected,
  }) async {
    try {
      const double markerSize = 60;

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      final pinColor = isSelected ? AppColors.primaryColor : AppColors.greyColor;

      _drawMarkerPin(canvas, markerSize, pinColor);

      ui.Image? profileImage;
      try {
        if (profileImageUrl.isNotEmpty && Uri.tryParse(profileImageUrl) != null) {
          profileImage = await _loadCachedNetworkImage(profileImageUrl);
        }
      } catch (e) {
        logger.w('Failed to load profile image for marker: $e');
      }

      if (profileImage != null) {
        _drawProfileImage(canvas, markerSize, profileImage);
      } else {
        _drawDefaultAvatar(canvas, markerSize);
      }

      final picture = recorder.endRecording();
      final img = await picture.toImage(
        markerSize.toInt(),
        markerSize.toInt(),
      );

      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);

      return BitmapDescriptor.bytes(
        byteData!.buffer.asUint8List(),
      );
    } catch (e) {
      logger.e('Error creating custom marker: $e');
      return BitmapDescriptor.defaultMarkerWithHue(
        isSelected ? BitmapDescriptor.hueOrange : BitmapDescriptor.hueViolet,
      );
    }
  }


  void _drawDefaultAvatar(Canvas canvas, double markerSize) {
    final Offset imageCenter = Offset(markerSize / 2, markerSize * 0.35);
    const double imageRadius = 16;

    final backgroundPaint = Paint()
      ..color = Colors.grey[300]!
      ..style = PaintingStyle.fill;

    canvas.drawCircle(imageCenter, imageRadius, backgroundPaint);

    final iconPaint = Paint()
      ..color = Colors.grey[600]!
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(imageCenter.dx, imageCenter.dy - 3),
      5,
      iconPaint,
    );

    final bodyPath = Path();
    bodyPath.moveTo(imageCenter.dx - 8, imageCenter.dy + 12);
    bodyPath.lineTo(imageCenter.dx - 5, imageCenter.dy + 4);
    bodyPath.lineTo(imageCenter.dx + 5, imageCenter.dy + 4);
    bodyPath.lineTo(imageCenter.dx + 8, imageCenter.dy + 12);
    bodyPath.close();
    canvas.drawPath(bodyPath, iconPaint);

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(imageCenter, imageRadius, borderPaint);
  }


  void _drawMarkerPin(Canvas canvas, double size, Color pinColor) {
    final paint = Paint()
      ..color = pinColor
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    final double circleRadius = size * 0.35;
    final Offset circleCenter = Offset(size / 2, size * 0.35);

    canvas.drawCircle(
      Offset(circleCenter.dx + 2, circleCenter.dy + 2),
      circleRadius,
      shadowPaint,
    );

    canvas.drawCircle(circleCenter, circleRadius, paint);

    final trianglePath = Path();
    trianglePath.moveTo(size / 2, size * 0.65);
    trianglePath.lineTo(size * 0.35, size * 0.50);
    trianglePath.lineTo(size * 0.65, size * 0.50);
    trianglePath.close();

    canvas.drawPath(trianglePath, paint);

    final triangleTip = Path();
    triangleTip.moveTo(size / 2, size * 0.85);
    triangleTip.lineTo(size * 0.45, size * 0.70);
    triangleTip.lineTo(size * 0.55, size * 0.70);
    triangleTip.close();

    canvas.drawPath(triangleTip, paint);
  }




  Future<ui.Image> _loadCachedNetworkImage(String url) async {
    final imageProvider = CachedNetworkImageProvider(
      url,
      maxWidth: 60,
      maxHeight: 60,
      errorListener: (exception) {
        logger.w('Image load error for URL: $url, Error: $exception');
      },
    );

    final completer = Completer<ImageInfo>();
    ImageStreamListener? listener;

    final stream = imageProvider.resolve(const ImageConfiguration(
      size: Size(32, 32),
    ));

    listener = ImageStreamListener(
          (info, _) {
        if (!completer.isCompleted) {
          completer.complete(info);
          stream.removeListener(listener!);
        }
      },
      onError: (error, stackTrace) {
        if (!completer.isCompleted) {
          completer.completeError(error);
          stream.removeListener(listener!);
        }
      },
    );

    stream.addListener(listener);

    try {
      final imageInfo = await completer.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          stream.removeListener(listener!);
          throw TimeoutException('Image loading timed out for: $url');
        },
      );

      return imageInfo.image;
    } catch (e) {
      stream.removeListener(listener!);
      rethrow;
    }
  }


  void _drawProfileImage(Canvas canvas, double markerSize, ui.Image profileImage) {
    final Offset imageCenter = Offset(markerSize / 2, markerSize * 0.35);
    const double imageRadius = 16;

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

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(imageCenter, imageRadius, borderPaint);
  }

  void _onMarkerTapped(MapUser user) async {
    logger.d('Marker tapped: ${user.name}');

    selectedMarkerId.value = user.id;
    selectedUser.value = user;
    showUserCard.value = true;

    final updatedMarkers = <Marker>{};

    for (final u in mapUsers) {
      final isSelected = u.id == user.id;

      final icon = await _createProfileMarker(
        profileImageUrl: u.image,
        isSelected: isSelected,
      );

      updatedMarkers.add(
        Marker(
          markerId: MarkerId(u.id),
          position: u.latLng,
          icon: icon,
          anchor: const Offset(0.5, 1.0),
          consumeTapEvents: true,
          onTap: () => _onMarkerTapped(u),
        ),
      );
    }

    markers.value = updatedMarkers;
  }

  Future<void> onTapMapUserHi() async {
    if (selectedUser.value == null || isRejectingUser.value) return;

    try {
      isRejectingUser.value = true;

      final userId = int.parse(selectedUser.value!.id);
      final userName =(selectedUser.value!.name);

      final messageData = {
        'receiver_id': userId,
        'content': 'Hello user $userName',
        'message_type': 1,
      };

      final response = await homeRepo.sendMessageApi(data: messageData);

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );

        final currentUserId = selectedUser.value!.id;
        feedUsers.removeWhere((user) => user.id.toString() == currentUserId);
        mapUsers.removeWhere((user) => user.id == currentUserId);
        markers.removeWhere((marker) => marker.markerId.value == currentUserId);

        hideUserCard();

        // Load more users in background if running low
        if (feedUsers.length <= 3 && hasMoreUsers.value && !isLoadingInBackground.value) {
          _loadUsers(isPagination: true, silent: true);
        }

        if (feedUsers.isEmpty && !hasMoreUsers.value) {
          _showNoMoreUsersToast();
        }
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      logger.e('Error sending message from map: $e');
      CustomToastMessage.showToast(
        'Failed to send message',
        ToastType.error,
      );
    } finally {
      isRejectingUser.value = false;
    }
  }

  Future<void> onTapMapUserClose() async {
    if (selectedUser.value == null || isRejectingUser.value) return;

    try {
      isRejectingUser.value = true;

      final userId = int.parse(selectedUser.value!.id);

      final response = await homeRepo.rejectUserApi(
        targetUserId: userId,
      );

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );

        final currentUserId = selectedUser.value!.id;
        feedUsers.removeWhere((user) => user.id.toString() == currentUserId);
        mapUsers.removeWhere((user) => user.id == currentUserId);
        markers.removeWhere((marker) => marker.markerId.value == currentUserId);

        hideUserCard();

        // Load more users in background if running low
        if (feedUsers.length <= 3 && hasMoreUsers.value && !isLoadingInBackground.value) {
          _loadUsers(isPagination: true, silent: true);
        }

        if (feedUsers.isEmpty && !hasMoreUsers.value) {
          _showNoMoreUsersToast();
        }
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      logger.e('Error rejecting user from map: $e');
      CustomToastMessage.showToast(
        'Failed to reject user',
        ToastType.error,
      );
    } finally {
      isRejectingUser.value = false;
    }
  }

  Future<void> _initializeMap() async {
    await _loadMarkerIcon();
    await _initLocation();
  }

  Future<void> _loadMarkerIcon() async {
    _markerIcon = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(30, 30)),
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

    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(currentLatLng.value, 14),
      );
    }
  }

  void _reloadAllUsers() {
    currentSkip.value = 0;
    hasMoreUsers.value = true;
    currentCardIndex.value = 0;
    feedUsers.clear();
    _clearMapState();

    _loadUsers();
  }

  Future<void> _loadUsers({bool isPagination = false, bool silent = false}) async {
    // Prevent multiple simultaneous loads
    if ((!silent && isFeedLoading.value) || (silent && isLoadingInBackground.value)) {
      return;
    }

    if (!hasMoreUsers.value && isPagination) {
      return;
    }

    try {
      if (silent) {
        isLoadingInBackground.value = true;
      } else {
        isFeedLoading.value = true;
        if (!isPagination) {
          isMapLoading.value = true;
        }
      }

      final queryParams = _buildQueryParams();

      final ApiResponse response = await homeRepo.getFeedListApi(
        queryParams: queryParams,
      );

      if (response.isSuccess && response.data != null) {
        await _processResponse(response.data, isPagination);
      } else {
        if (!silent) {
          CustomToastMessage.showToast(
            response.message,
            ToastType.error,
          );
        }
      }
    } catch (e) {
      logger.e('Error loading users: $e');
      if (!silent) {
        CustomToastMessage.showToast(
          StrConst.homeFailedToLoadUsers.tr,
          ToastType.error,
        );
      }
    } finally {
      if (silent) {
        isLoadingInBackground.value = false;
      } else {
        isFeedLoading.value = false;
        if (!isPagination) {
          isMapLoading.value = false;
        }
      }
    }
  }

  Map<String, dynamic> _buildQueryParams() {
    final queryParams = <String, dynamic>{
      'lat': currentLatLng.value.latitude,
      'lng': currentLatLng.value.longitude,
      'radius': distanceKm.value.toInt(),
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

    return queryParams;
  }

  Future<void> _processResponse(dynamic data, bool isPagination) async {
    if (data is! List) {
      CustomToastMessage.showToast(
        StrConst.homeInvalidResponseFormat.tr,
        ToastType.error,
      );
      return;
    }

    final List<HomeFeedModel> newUsers = (data as List)
        .map((json) => HomeFeedModel.fromJson(json))
        .where((user) => user.fName.isNotEmpty && user.age != null && user.age! > 0)
        .toList();

    if (isPagination) {
      if (newUsers.isEmpty) {
        hasMoreUsers.value = false;
      } else {
        feedUsers.addAll(newUsers);
        currentSkip.value += newUsers.length;

        if (newUsers.length < pageLimit) {
          hasMoreUsers.value = false;
        }

        // Also add to map
        await _addUsersToMap(newUsers);
      }
    } else {
      if (newUsers.isEmpty) {
        hasMoreUsers.value = false;
        feedUsers.clear();
      } else {
        feedUsers.value = newUsers;
        currentSkip.value = newUsers.length;

        if (newUsers.length < pageLimit) {
          hasMoreUsers.value = false;
        }
      }

      await _buildMapData(newUsers);
    }
  }

  Future<void> _addUsersToMap(List<HomeFeedModel> users) async {
    logger.d('Adding ${users.length} users to map');

    for (var user in users) {
      if (_isValidMapUser(user)) {
        String imageUrl;
        if (user.profileImg.isEmpty) {
          imageUrl = '';
        } else if (user.profileImg.startsWith('http')) {
          imageUrl = user.profileImg;
        } else {
          imageUrl = '${UrlConst.imageBaseUrl}${user.profileImg}';
        }

        final mapUser = MapUser(
          id: user.id.toString(),
          name: '${user.fName} ${user.lName ?? ''}'.trim(),
          age: user.age!,
          image: imageUrl,
          latLng: LatLng(user.lat!, user.long!),
          hometownCity: user.hometownCity,
          currentCity: user.currentCity,
          distanceKm: user.distanceKm,
        );

        mapUsers.add(mapUser);

        // Add marker
        final icon = await _createProfileMarker(
          profileImageUrl: imageUrl,
          isSelected: false,
        );

        markers.add(
          Marker(
            markerId: MarkerId(user.id.toString()),
            position: LatLng(user.lat!, user.long!),
            icon: icon,
            anchor: const Offset(0.5, 1.0),
            consumeTapEvents: true,
            onTap: () => _onMarkerTapped(mapUser),
          ),
        );
      }
    }

    markers.refresh();
    logger.d('Total markers after adding: ${markers.length}');
  }

  Future<void> _buildMapData(List<HomeFeedModel> users) async {
    mapUsers.clear();
    markers.clear();

    logger.d('Building map data for ${users.length} users');

    for (var user in users) {
      if (_isValidMapUser(user)) {
        String imageUrl;
        if (user.profileImg.isEmpty) {
          imageUrl = '';
        } else if (user.profileImg.startsWith('http')) {
          imageUrl = user.profileImg;
        } else {
          imageUrl = '${UrlConst.imageBaseUrl}${user.profileImg}';
        }

        mapUsers.add(MapUser(
          id: user.id.toString(),
          name: '${user.fName} ${user.lName ?? ''}'.trim(),
          age: user.age!,
          image: imageUrl,
          latLng: LatLng(user.lat!, user.long!),
          hometownCity: user.hometownCity,
          currentCity: user.currentCity,
          distanceKm: user.distanceKm,
        ));
      }
    }

    logger.d('Total mapUsers added: ${mapUsers.length}');

    if (mapUsers.isNotEmpty) {
      await buildUserMarkers();
      logger.d('Markers built, count: ${markers.length}');

      await Future.delayed(const Duration(milliseconds: 300));

      if (mapController != null) {
        _animateCameraToMarkers();
      }
    } else {
      logger.w('No valid map users to display');
    }
  }

  bool _isValidMapUser(HomeFeedModel user) {
    return user.fName.isNotEmpty &&
        user.age != null &&
        user.age! > 0 &&
        user.lat != null &&
        user.long != null &&
        user.lat != 0.0 &&
        user.long != 0.0;
  }

  Future<void> _animateCameraToMarkers() async {
    if (mapUsers.length == 1) {
      await mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(mapUsers.first.latLng, 15),
      );
      logger.d('Camera moved to single marker position');
    } else {
      final bounds = _calculateBounds(mapUsers.map((u) => u.latLng).toList());
      await mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 80),
      );
      logger.d('Camera moved to bounds for multiple markers');
    }
  }

  LatLngBounds _calculateBounds(List<LatLng> positions) {
    if (positions.isEmpty) {
      return LatLngBounds(
        southwest: currentLatLng.value,
        northeast: currentLatLng.value,
      );
    }

    double minLat = positions.first.latitude;
    double maxLat = positions.first.latitude;
    double minLng = positions.first.longitude;
    double maxLng = positions.first.longitude;

    for (var pos in positions) {
      if (pos.latitude < minLat) minLat = pos.latitude;
      if (pos.latitude > maxLat) maxLat = pos.latitude;
      if (pos.longitude < minLng) minLng = pos.longitude;
      if (pos.longitude > maxLng) maxLng = pos.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  void _clearMapState() {
    showUserCard.value = false;
    selectedUser.value = null;
    selectedMarkerId.value = null;
    markers.clear();
    mapUsers.clear();
  }

  void _syncMapWithCurrentCard() async {
    if (feedUsers.isEmpty || currentCardIndex.value >= feedUsers.length) {
      return;
    }

    final currentUser = feedUsers[currentCardIndex.value];
    final userId = currentUser.id.toString();

    final mapUser = mapUsers.firstWhereOrNull((u) => u.id == userId);
    if (mapUser != null) {
      selectedMarkerId.value = userId;
      selectedUser.value = mapUser;
      showUserCard.value = true;

      final updatedMarkers = <Marker>{};

      for (final user in mapUsers) {
        final isSelected = user.id == userId;

        final icon = await _createProfileMarker(
          profileImageUrl: user.image,
          isSelected: isSelected,
        );

        updatedMarkers.add(
          Marker(
            markerId: MarkerId(user.id),
            position: user.latLng,
            icon: icon,
            anchor: const Offset(0.5, 1.0),
            consumeTapEvents: true,
            onTap: () => _onMarkerTapped(user),
          ),
        );
      }

      markers.value = updatedMarkers;

      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(mapUser.latLng, 15),
      );
    }
  }

  void _showNoMoreUsersToast() {
    String filterName = _getFilterName();
    CustomToastMessage.showToast(
      filterName.isEmpty
          ? StrConst.homeNoMoreUsers.tr
          : StrConst.homeNoMoreUsersInFilter.tr,
      ToastType.info,
    );
  }

  String _getFilterName() {
    switch (selectedFilter.value) {
      case 0:
        return StrConst.homeInSameCity.tr;
      case 1:
        return StrConst.homeInSameState.tr;
      case 2:
        return StrConst.homeInSameCountry.tr;
      case 3:
        return StrConst.homeInNewArrivals.tr;
      default:
        return '';
    }
  }
}