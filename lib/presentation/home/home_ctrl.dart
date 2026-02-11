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

/*
class HomeCtrl extends GetxController {
  final HomeRepo homeRepo;

  HomeCtrl(this.homeRepo);

  RxInt selectedFilter = (-1).obs;
  RxInt viewType = 0.obs;
  RxInt currentCardIndex = 0.obs;

  late PageController pageController;

  GoogleMapController? mapController;

  final Rx<LatLng> currentLatLng = const LatLng(28.4595, 77.0266).obs;

  RxDouble currentZoom = 13.0.obs;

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
  final Set<int> _loadedUserIds = {};

  final RxString selectedCategory = ''.obs;
  final RxDouble distanceKm = 0.0.obs;

  final RxBool isRejectingUser = false.obs;

  final RxBool isProgrammaticSwipe = false.obs;
  final RxString pendingRemovalUserId = ''.obs;

  final RxBool isLoadingInBackground = false.obs;

  List<String> get filterOptions => [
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

    if (selectedFilter.value == index) {
      selectedFilter.value = -1;
      selectedCategory.value = '';
      distanceKm.value = 0.0;
    } else {
      selectedFilter.value = index;
      selectedCategory.value = filterOptions[index];
      distanceKm.value = getDefaultRadius(index);
    }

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

  void onCameraMove(CameraPosition position) {
    currentZoom.value = position.zoom;
  }

  Future<void> zoomInAtTap(LatLng target) async {
    if (mapController == null) return;

    const double zoomStep = 1.8;   // Google-like zoom step
    const double maxZoom = 18.0;   // Safe max zoom

    final double newZoom =
    (currentZoom.value + zoomStep).clamp(currentZoom.value, maxZoom);

    await mapController!.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: target,
          zoom: newZoom,
        ),
      ),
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

    if (isProgrammaticSwipe.value && pendingRemovalUserId.value.isNotEmpty) {
      final userId = pendingRemovalUserId.value;

      mapUsers.removeWhere((user) => user.id == userId);
      markers.removeWhere((marker) => marker.markerId.value == userId);

      isProgrammaticSwipe.value = false;
      pendingRemovalUserId.value = '';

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
        'content': 'Hello $currentUserName',
        'message_type': 1,
      };

      final response = await homeRepo.sendMessageApi(data: messageData);

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );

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

  Future<void> _removeCurrentCardWithAnimation(CardSwiperDirection direction) async {
    if (feedUsers.isEmpty) return;

    final currentIndex = currentCardIndex.value;
    if (currentIndex >= feedUsers.length) return;

    final userId = feedUsers[currentIndex].id.toString();
    final userIdInt = feedUsers[currentIndex].id;

    isProgrammaticSwipe.value = true;
    pendingRemovalUserId.value = userId;

    _loadedUserIds.remove(userIdInt);

    swiperController.swipe(direction);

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
        'content': 'Hello $userName',
        'message_type': 1,
      };

      final response = await homeRepo.sendMessageApi(data: messageData);

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );

        final currentUserId = selectedUser.value!.id;
        _loadedUserIds.remove(int.parse(currentUserId));
        feedUsers.removeWhere((user) => user.id.toString() == currentUserId);
        mapUsers.removeWhere((user) => user.id == currentUserId);
        markers.removeWhere((marker) => marker.markerId.value == currentUserId);

        hideUserCard();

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
        _loadedUserIds.remove(int.parse(currentUserId));
        feedUsers.removeWhere((user) => user.id.toString() == currentUserId);
        mapUsers.removeWhere((user) => user.id == currentUserId);
        markers.removeWhere((marker) => marker.markerId.value == currentUserId);

        hideUserCard();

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
    _loadedUserIds.clear();
    _clearMapState();

    _loadUsers();
  }


  Future<void> _loadUsers({bool isPagination = false, bool silent = false}) async {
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
      // if (!silent) {
      //   CustomToastMessage.showToast(
      //     StrConst.homeFailedToLoadUsers.tr,
      //     ToastType.error,
      //   );
      // }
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
      'skip': currentSkip.value,
      'limit': pageLimit,
    };

    if (selectedFilter.value != -1) {
      queryParams['radius'] = distanceKm.value.toInt();

      switch (selectedFilter.value) {
        case 0:
          if (app.userModel.value.addresses.isNotEmpty) {
            queryParams['city_id'] = app.userModel.value.currentAddress?.cityId;
          }
          break;
        case 1:
          if (app.userModel.value.addresses.isNotEmpty) {
            queryParams['state_id'] = app.userModel.value.currentAddress?.stateId;
          }
          break;
        case 2:
          if (app.userModel.value.addresses.isNotEmpty) {
            queryParams['country_id'] = app.userModel.value.currentAddress?.countryId;
          }
          break;
        case 3:
          queryParams['is_new_here'] = 1;
          break;
      }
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

    final List<HomeFeedModel> allNewUsers = (data as List)
        .map((json) => HomeFeedModel.fromJson(json))
        .where((user) => user.fName.isNotEmpty && user.age != null && user.age! > 0)
        .toList();

    final List<HomeFeedModel> newUsers = allNewUsers
        .where((user) => !_loadedUserIds.contains(user.id))
        .toList();

    for (var user in newUsers) {
      _loadedUserIds.add(user.id);
    }

    if (isPagination) {
      if (newUsers.isEmpty && allNewUsers.isEmpty) {
        hasMoreUsers.value = false;
      } else if (newUsers.isEmpty && allNewUsers.isNotEmpty) {
        currentSkip.value += allNewUsers.length;
        _loadUsers(isPagination: true, silent: true);
        return;
      } else {
        feedUsers.addAll(newUsers);
        currentSkip.value += allNewUsers.length;

        if (allNewUsers.length < pageLimit) {
          hasMoreUsers.value = false;
        }

        await _addUsersToMap(newUsers);
      }
    } else {
      if (newUsers.isEmpty && allNewUsers.isEmpty) {
        hasMoreUsers.value = false;
        feedUsers.clear();
      } else {
        feedUsers.value = newUsers;
        currentSkip.value = allNewUsers.length;

        if (allNewUsers.length < pageLimit) {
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
}*/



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

  RxInt selectedFilter = (-1).obs;
  RxInt viewType = 0.obs;
  RxInt currentCardIndex = 0.obs;

  late PageController pageController;

  GoogleMapController? mapController;

  final Rx<LatLng> currentLatLng = const LatLng(28.4595, 77.0266).obs;

  RxDouble currentZoom = 13.0.obs;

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
  final Set<int> _interactedUserIds = {};

  final RxString selectedCategory = ''.obs;
  final RxDouble distanceKm = 0.0.obs;

  final RxBool isRejectingUser = false.obs;

  final RxBool isProgrammaticSwipe = false.obs;
  final RxString pendingRemovalUserId = ''.obs;

  final RxBool isLoadingInBackground = false.obs;

  List<String> get filterOptions => [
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

    if (selectedFilter.value == index) {
      selectedFilter.value = -1;
      selectedCategory.value = '';
      distanceKm.value = 0.0;
    } else {
      selectedFilter.value = index;
      selectedCategory.value = filterOptions[index];
      distanceKm.value = getDefaultRadius(index);
    }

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

  void onCameraMove(CameraPosition position) {
    currentZoom.value = position.zoom;
  }

  Future<void> zoomInAtTap(LatLng target) async {
    if (mapController == null) return;

    const double zoomStep = 1.8;
    const double maxZoom = 18.0;

    final double newZoom =
    (currentZoom.value + zoomStep).clamp(currentZoom.value, maxZoom);

    await mapController!.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: target,
          zoom: newZoom,
        ),
      ),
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
    logger.d('Card swiped - Previous: $previousIndex, Current: $currentIndex, Programmatic: ${isProgrammaticSwipe.value}');

    if (isProgrammaticSwipe.value && pendingRemovalUserId.value.isNotEmpty) {
      final userId = pendingRemovalUserId.value;

      feedUsers.removeWhere((user) => user.id.toString() == userId);
      mapUsers.removeWhere((user) => user.id == userId);
      markers.removeWhere((marker) => marker.markerId.value == userId);

      isProgrammaticSwipe.value = false;
      pendingRemovalUserId.value = '';

      logger.i('User removed - Remaining feed: ${feedUsers.length}');

      currentCardIndex.value = 0;

      _checkAndLoadMore();

      return true;
    }

    if (currentIndex == null) {
      if (!hasMoreUsers.value && feedUsers.isEmpty) {
        _showNoMoreUsersToast();
      }
      return false;
    }

    currentCardIndex.value = currentIndex;
    _checkAndLoadMore();

    return true;
  }

  void _checkAndLoadMore() {
    final remainingUsers = feedUsers.length - currentCardIndex.value;

    logger.i('Check pagination - Remaining: $remainingUsers, Index: ${currentCardIndex.value}, Feed: ${feedUsers.length}, HasMore: ${hasMoreUsers.value}');

    if (remainingUsers <= 3 && hasMoreUsers.value && !isLoadingInBackground.value) {
      logger.i('Triggering pagination - low on users');
      _loadUsers(isPagination: true, silent: true);
    }

    if (feedUsers.isEmpty && !hasMoreUsers.value) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _showNoMoreUsersToast();
      });
    }
  }

  Future<void> onTapUserHi() async {
    if (feedUsers.isEmpty || isRejectingUser.value) return;

    try {
      isRejectingUser.value = true;

      final currentUser = feedUsers[currentCardIndex.value];
      final currentUserName = currentUser.fName;

      logger.i('Sending Hi to user: ${currentUser.id}');

      final messageData = {
        'receiver_id': currentUser.id,
        'content': 'Hello $currentUserName',
        'message_type': 1,
      };

      final response = await homeRepo.sendMessageApi(data: messageData);

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );

        _interactedUserIds.add(currentUser.id);
        logger.i('User ${currentUser.id} marked as interacted, Total interacted: ${_interactedUserIds.length}');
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

      logger.i('Rejecting user: ${currentUser.id}');

      final response = await homeRepo.rejectUserApi(
        targetUserId: currentUser.id,
      );

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );

        _interactedUserIds.add(currentUser.id);
        logger.i('User ${currentUser.id} rejected, Total interacted: ${_interactedUserIds.length}');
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

  Future<void> _removeCurrentCardWithAnimation(CardSwiperDirection direction) async {
    if (feedUsers.isEmpty) return;

    final currentIndex = currentCardIndex.value;
    if (currentIndex >= feedUsers.length) return;

    final userId = feedUsers[currentIndex].id.toString();

    isProgrammaticSwipe.value = true;
    pendingRemovalUserId.value = userId;

    swiperController.swipe(direction);
  }

  Future<void> buildUserMarkers() async {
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
      final userName = selectedUser.value!.name;

      final messageData = {
        'receiver_id': userId,
        'content': 'Hello $userName',
        'message_type': 1,
      };

      final response = await homeRepo.sendMessageApi(data: messageData);

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );

        final currentUserId = selectedUser.value!.id;
        _interactedUserIds.add(int.parse(currentUserId));
        feedUsers.removeWhere((user) => user.id.toString() == currentUserId);
        mapUsers.removeWhere((user) => user.id == currentUserId);
        markers.removeWhere((marker) => marker.markerId.value == currentUserId);

        hideUserCard();
        _checkAndLoadMore();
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
        _interactedUserIds.add(int.parse(currentUserId));
        feedUsers.removeWhere((user) => user.id.toString() == currentUserId);
        mapUsers.removeWhere((user) => user.id == currentUserId);
        markers.removeWhere((marker) => marker.markerId.value == currentUserId);

        hideUserCard();
        _checkAndLoadMore();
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
    _interactedUserIds.clear();
    _clearMapState();

    _loadUsers();
  }

  Future<void> _loadUsers({bool isPagination = false, bool silent = false}) async {
    if ((!silent && isFeedLoading.value) || (silent && isLoadingInBackground.value)) {
      logger.w('Already loading users, skipping request');
      return;
    }

    if (!hasMoreUsers.value && isPagination) {
      logger.i('No more users available, skipping pagination');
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

      logger.i('API Call - Skip: ${queryParams['skip']}, Limit: ${queryParams['limit']}, Interacted: ${_interactedUserIds.length}');

      final ApiResponse response = await homeRepo.getFeedListApi(
        queryParams: queryParams,
      );

      if (response.isSuccess && response.data != null) {
        await _processResponse(response.data, isPagination);
      } else {
        logger.e('API Failed: ${response.message}');
        if (!silent) {
          CustomToastMessage.showToast(
            response.message,
            ToastType.error,
          );
        }
        if (isPagination) {
          hasMoreUsers.value = false;
        }
      }
    } catch (e) {
      logger.e('Error loading users: $e');
      if (isPagination) {
        hasMoreUsers.value = false;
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
      'skip': currentSkip.value,
      'limit': pageLimit,
    };

    if (selectedFilter.value != -1) {
      queryParams['radius'] = distanceKm.value.toInt();

      switch (selectedFilter.value) {
        case 0:
          if (app.userModel.value.addresses.isNotEmpty) {
            queryParams['city_id'] = app.userModel.value.currentAddress?.cityId;
          }
          break;
        case 1:
          if (app.userModel.value.addresses.isNotEmpty) {
            queryParams['state_id'] = app.userModel.value.currentAddress?.stateId;
          }
          break;
        case 2:
          if (app.userModel.value.addresses.isNotEmpty) {
            queryParams['country_id'] = app.userModel.value.currentAddress?.countryId;
          }
          break;
        case 3:
          queryParams['is_new_here'] = 1;
          break;
      }
    }

    return queryParams;
  }

  Future<void> _processResponse(dynamic data, bool isPagination) async {
    if (data is! List) {
      logger.e('Invalid response format: expected List, got ${data.runtimeType}');
      CustomToastMessage.showToast(
        StrConst.homeInvalidResponseFormat.tr,
        ToastType.error,
      );
      return;
    }

    final List<HomeFeedModel> allNewUsers = (data as List)
        .map((json) => HomeFeedModel.fromJson(json))
        .where((user) => user.fName.isNotEmpty && user.age != null && user.age! > 0)
        .toList();

    final List<HomeFeedModel> newUsers = allNewUsers
        .where((user) => !_interactedUserIds.contains(user.id))
        .toList();

    logger.i('Response - Total: ${allNewUsers.length}, New: ${newUsers.length}, Filtered: ${allNewUsers.length - newUsers.length}');

    if (isPagination) {
      if (allNewUsers.isEmpty) {
        logger.i('Pagination complete - no more data from backend');
        hasMoreUsers.value = false;
        if (feedUsers.isEmpty) {
          _showNoMoreUsersToast();
        }
      } else if (newUsers.isEmpty && allNewUsers.isNotEmpty) {
        logger.w('All ${allNewUsers.length} users already interacted, fetching next batch');
        currentSkip.value += allNewUsers.length;
        if (allNewUsers.length < pageLimit) {
          hasMoreUsers.value = false;
          _showNoMoreUsersToast();
        } else {
          _loadUsers(isPagination: true, silent: true);
        }
        return;
      } else {
        feedUsers.addAll(newUsers);
        currentSkip.value += allNewUsers.length;
        logger.i('Added ${newUsers.length} users, Total feed: ${feedUsers.length}, Next skip: ${currentSkip.value}');

        if (allNewUsers.length < pageLimit) {
          hasMoreUsers.value = false;
        }

        await _addUsersToMap(newUsers);
      }
    } else {
      if (allNewUsers.isEmpty) {
        logger.i('Initial load - no users found');
        hasMoreUsers.value = false;
        feedUsers.clear();
        _showNoMoreUsersToast();
      } else {
        feedUsers.value = newUsers;
        currentSkip.value = allNewUsers.length;
        logger.i('Initial load - ${newUsers.length} users, Next skip: ${currentSkip.value}');

        if (allNewUsers.length < pageLimit) {
          hasMoreUsers.value = false;
        }

        if (newUsers.isEmpty && allNewUsers.isNotEmpty) {
          logger.w('Initial batch all interacted, loading next');
          currentSkip.value = allNewUsers.length;
          _loadUsers(isPagination: true, silent: true);
          return;
        }
      }

      await _buildMapData(newUsers);
    }
  }

  Future<void> _addUsersToMap(List<HomeFeedModel> users) async {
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
  }

  Future<void> _buildMapData(List<HomeFeedModel> users) async {
    mapUsers.clear();
    markers.clear();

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

    if (mapUsers.isNotEmpty) {
      await buildUserMarkers();
      await Future.delayed(const Duration(milliseconds: 300));

      if (mapController != null) {
        _animateCameraToMarkers();
      }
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
    } else {
      final bounds = _calculateBounds(mapUsers.map((u) => u.latLng).toList());
      await mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 80),
      );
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