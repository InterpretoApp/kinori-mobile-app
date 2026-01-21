import 'dart:async';
import 'dart:ui';
import 'dart:ui' as ui;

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

  final RxBool isMapDataLoading = false.obs;
  final RxBool isRejectingUser = false.obs;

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

    if (viewType.value == 0) {
      currentSkip.value = 0;
      hasMoreUsers.value = true;
      feedUsers.clear();
      _loadFeedUsers();
    } else {
      _loadMapUsers();
    }
  }

  Future<void> _loadFeedUsers({bool isPagination = false}) async {
    if (isFeedLoading.value || (!hasMoreUsers.value && isPagination)) return;

    try {
      isFeedLoading.value = true;

      final queryParams = <String, dynamic>{
        'view': 'list',
        'skip': currentSkip.value,
        'lat': currentLatLng.value.latitude,
        'lng': currentLatLng.value.longitude,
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
              .where((user) => user.fName.isNotEmpty && user.age != null && user.age! > 0)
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
            StrConst.homeInvalidResponseFormat.tr,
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
        StrConst.homeFailedToLoadUsers.tr,
        ToastType.error,
      );
    } finally {
      isFeedLoading.value = false;
    }
  }

  Future<void> _loadMapUsers() async {
    if (isMapDataLoading.value) return;

    try {
      isMapDataLoading.value = true;
      isMapLoading.value = true;

      showUserCard.value = false;
      selectedUser.value = null;

      markers.clear();
      mapUsers.clear();

      final queryParams = <String, dynamic>{
        'view': 'map',
        'lat': currentLatLng.value.latitude,
        'lng': currentLatLng.value.longitude,
        'radius': distanceKm.value.toInt(),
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

          logger.d('Map users count: ${usersList.length}');

          for (var json in usersList) {
            final user = HomeFeedModel.fromJson(json);
            logger.d('User: ${user.fName}, lat: ${user.lat}, long: ${user.long}');

            if (user.fName.isNotEmpty &&
                user.age != null &&
                user.age! > 0 &&
                user.lat != null &&
                user.long != null &&
                user.lat != 0.0 &&
                user.long != 0.0) {

              final imageUrl = user.profileImg.startsWith('http')
                  ? user.profileImg
                  : '${UrlConst.imageBaseUrl}${user.profileImg}';

              mapUsers.add(MapUser(
                id: user.id.toString(),
                name: '${user.fName} ${user.lName ?? ''}',
                age: user.age!,
                image: imageUrl,
                latLng: LatLng(user.lat!, user.long!),
                hometownCity: user.hometownCity,
                currentCity: user.currentCity,
              ));

              logger.d('Added map user: ${user.fName} at ${user.lat}, ${user.long}');
            }
          }

          logger.d('Total mapUsers added: ${mapUsers.length}');

          if (mapUsers.isNotEmpty) {
            await buildUserMarkers();
            logger.d('Markers built, count: ${markers.length}');

            await Future.delayed(const Duration(milliseconds: 300));

            if (mapController != null) {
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
          } else {
            logger.w('No valid map users to display');
          }

          logger.d('Total markers created: ${markers.length}');
        }
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      logger.e('Error loading map users: $e');
      CustomToastMessage.showToast(
        StrConst.homeFailedToLoadMapUsers.tr,
        ToastType.error,
      );
    } finally {
      isMapDataLoading.value = false;
      isMapLoading.value = false;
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
      filterName.isEmpty ? StrConst.homeNoMoreUsers.tr : '${StrConst.homeNoMoreUsersInFilter.tr}',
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

  Future<void> onTapUserHi() async {
    if (feedUsers.isEmpty) return;

    if (isRejectingUser.value) return;

    try {
      isRejectingUser.value = true;

      final currentUser = feedUsers[0].id;

      final messageData = {
        'receiver_id': currentUser,
        'content': 'Hello user $currentUser',
        'message_type': 1,
      };

      final response = await homeRepo.sendMessageApi(data: messageData);

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );

        if (feedUsers.length > 1 || hasMoreUsers.value) {
          swiperController.swipe(CardSwiperDirection.left);
        } else {
          _showNoMoreUsersToast();
        }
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
    if (feedUsers.isEmpty) return;

    if (isRejectingUser.value) return;

    try {
      isRejectingUser.value = true;

      final currentUser = feedUsers.first;

      final response = await homeRepo.rejectUserApi(
        targetUserId: currentUser.id,
      );

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );

        if (feedUsers.length > 1 || hasMoreUsers.value) {
          swiperController.swipe(CardSwiperDirection.right);
        } else {
          _showNoMoreUsersToast();
        }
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

  void applyFilters() {
    Get.back();

    if (viewType.value == 0) {
      currentSkip.value = 0;
      hasMoreUsers.value = true;
      feedUsers.clear();
      _loadFeedUsers();
    } else {
      _loadMapUsers();
    }
  }

  Future<void> _initializeMap() async {
    await _loadMarkerIcon();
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

    if (index == 1) {
      _loadMapUsers();
    } else {
      currentSkip.value = 0;
      hasMoreUsers.value = true;
      feedUsers.clear();
      _loadFeedUsers();
    }
  }

  void onPageChanged(int index) {
    hideUserCard();
    viewType.value = index;

    if (index == 1) {
      _loadMapUsers();
    } else {
      currentSkip.value = 0;
      hasMoreUsers.value = true;
      feedUsers.clear();
      _loadFeedUsers();
    }
  }

  void resetToListView() {
    showUserCard.value = false;
    selectedUser.value = null;

    viewType.value = 0;

    if (pageController.hasClients) {
      pageController.jumpToPage(0);
    }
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

    Future.delayed(const Duration(milliseconds: 500), () {
      isMapLoading.value = false;

      if (mapUsers.isEmpty) {
        _loadMapUsers();
      }
    });
  }

  void recenter() {
    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentLatLng.value, 13),
    );
  }

  Future<BitmapDescriptor> createProfileMarkerWithPin({
    required String profileImageUrl,
  }) async {
    try {
      const double markerSize = 120;

      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);

      final markerImage = await _loadUiImage(AppAssets.locationMarkerImg);

      canvas.drawImageRect(
        markerImage,
        Rect.fromLTWH(
            0, 0, markerImage.width.toDouble(), markerImage.height.toDouble()),
        Rect.fromLTWH(0, 0, markerSize, markerSize),
        Paint()..isAntiAlias = true,
      );

      ui.Image? profileImage;
      try {
        profileImage = await _loadNetworkImage(profileImageUrl);
      } catch (e) {
        logger.e('Failed to load profile image, using placeholder: $e');
      }

      if (profileImage != null) {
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
      }

      final picture = recorder.endRecording();
      final img = await picture.toImage(
        markerSize.toInt(),
        markerSize.toInt(),
      );

      final byteData = await img.toByteData(format: ImageByteFormat.png);

      return BitmapDescriptor.bytes(
        byteData!.buffer.asUint8List(),
      );
    } catch (e) {
      logger.e('Error creating custom marker, using default: $e');
      return BitmapDescriptor.defaultMarker;
    }
  }

  Future<ui.Image> _loadUiImage(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    final codec = await instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  Future<ui.Image> _loadNetworkImage(String url) async {
    try {
      final completer = Completer<ImageInfo>();
      final stream = NetworkImage(url).resolve(const ImageConfiguration());

      stream.addListener(
        ImageStreamListener(
              (info, _) => completer.complete(info),
          onError: (error, stackTrace) {
            logger.e('Error loading network image: $error');
            completer.completeError(error);
          },
        ),
      );

      final imageInfo = await completer.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Image loading timed out');
        },
      );

      return imageInfo.image;
    } catch (e) {
      logger.e('Failed to load network image from $url: $e');
      rethrow;
    }
  }

  Future<void> buildUserMarkers() async {
    final tempMarkers = <Marker>{};

    logger.d('Building markers for ${mapUsers.length} users');

    for (final user in mapUsers) {
      try {
        logger.d('Creating marker for ${user.name} at ${user.latLng}');

        final icon = await createProfileMarkerWithPin(profileImageUrl: user.image);

        tempMarkers.add(
          Marker(
            markerId: MarkerId(user.id),
            position: user.latLng,
            icon: icon,
            anchor: const Offset(0.5, 0.5),
            consumeTapEvents: true,
            onTap: () {
              logger.d('Marker tapped: ${user.name}');
              selectedUser.value = user;
              showUserCard.value = true;
            },
          ),
        );

        logger.d('Marker created successfully for ${user.name}');
      } catch (e) {
        logger.e('Error creating marker for user ${user.id}: $e');
      }
    }

    markers.value = tempMarkers;

    logger.d('Finished building markers. Total: ${markers.length}');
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