import 'dart:async';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_core/firebase_core.dart';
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
import '../../core/routes/app_routes.dart';
import '../../core/services/init_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/remote_config_service.dart';
import '../../core/utils/logger.dart';
import '../../data/models/chat_model.dart';
import '../../data/models/home_feed_model.dart';
import '../../data/models/map_user_model.dart';
import '../../firebase_options.dart';
import '../utils/custom_toast_and_loader_component.dart';
import '../utils/toast_view.dart';
import '../utils/update_dialog.dart';


// ─────────────────────────────────────────────
// PAGINATION LOGGER HELPER
// ─────────────────────────────────────────────
class _PaginationLog {
  static int _apiCallCount = 0;
  static int _totalSwipes = 0;

  static void reset() {
    _apiCallCount = 0;
    _totalSwipes = 0;
    _divider('PAGINATION SESSION RESET');
  }

  static void _divider(String label) {
    logger.i('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    logger.i('  📋 $label');
    logger.i('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  static void apiCallStart({
    required int skip,
    required int limit,
    required bool isPagination,
    required bool silent,
    required int currentFeedCount,
    required int interactedCount,
    required int currentCardIndex,
    Map<String, dynamic>? extraParams,
  }) {
    _apiCallCount++;
    _divider('API CALL #$_apiCallCount');
    logger.i('  🌐 Type       : ${isPagination ? "PAGINATION" : "INITIAL LOAD"} | Silent: $silent');
    logger.i('  📤 Skip       : $skip  |  Limit: $limit');
    logger.i('  📦 Feed now   : $currentFeedCount cards in list');
    logger.i('  🚫 Interacted : $interactedCount users already seen');
    logger.i('  👆 Card index : $currentCardIndex');
    if (extraParams != null && extraParams.isNotEmpty) {
      logger.i('  🔍 Filters    : $extraParams');
    }
  }

  static void apiCallResult({
    required int totalFromApi,
    required int afterFilterCount,
    required int addedToFeed,
    required int duplicatesSkipped,
    required int alreadyInteracted,
    required int newSkip,
    required bool hasMore,
  }) {
    _divider('API RESULT #$_apiCallCount');
    logger.i('  📥 From API       : $totalFromApi users');
    logger.i('  ✅ After filters  : $afterFilterCount valid users');
    logger.i('  ➕ Added to feed  : $addedToFeed new users');
    logger.i('  🔁 Duplicates     : $duplicatesSkipped skipped (already in feed)');
    logger.i('  🚫 Interacted     : $alreadyInteracted skipped (already seen)');
    logger.i('  ⏭️  Next skip      : $newSkip');
    logger.i('  📄 Has more       : $hasMore');
  }

  static void onSwipe({
    required int swipeNumber,
    required int previousIndex,
    required int? currentIndex,
    required String direction,
    required bool isProgrammatic,
    required int feedLength,
    required int remaining,
    required bool hasMore,
    required bool willTriggerLoad,
    String? removedUserId,
  }) {
    _totalSwipes++;
    _divider('SWIPE #$_totalSwipes');
    logger.i('  👆 Type        : ${isProgrammatic ? "PROGRAMMATIC (button)" : "MANUAL (drag)"}');
    logger.i('  ➡️  Direction   : $direction');
    logger.i('  📍 Index       : $previousIndex → ${currentIndex ?? "END"}');
    logger.i('  📦 Feed size   : $feedLength cards total');
    logger.i('  🔢 Remaining   : $remaining cards after this');
    logger.i('  📄 Has more    : $hasMore');
    logger.i('  🌐 Trigger API : $willTriggerLoad');
    if (removedUserId != null) {
      logger.i('  🗑️  Removed ID  : $removedUserId');
    }
    logger.i('  🔢 Total API calls so far: $_apiCallCount');
  }

  static void checkAndLoadMore({
    required int feedLength,
    required int currentCardIndex,
    required int remaining,
    required bool hasMore,
    required bool isLoadingInBackground,
    required bool willLoad,
  }) {
    logger.i('─ checkAndLoadMore ─────────────────────────');
    logger.i('  Feed: $feedLength  |  CardIdx: $currentCardIndex  |  Remaining: $remaining');
    logger.i('  HasMore: $hasMore  |  BgLoading: $isLoadingInBackground');
    logger.i('  → ${willLoad ? "✅ WILL trigger background load" : "⏸️  Will NOT load"}');
  }

  static void duplicateDetected({
    required String userId,
    required String source,
  }) {
    logger.w('  ⚠️  DUPLICATE user $userId detected at [$source]');
  }

  static void feedState({
    required String label,
    required int feedLength,
    required int mapUsersLength,
    required int markersLength,
    required int interactedCount,
    required int skip,
    required bool hasMore,
    required int currentCardIndex,
  }) {
    logger.i('── Feed State: $label ──────────────');
    logger.i('  feedUsers   : $feedLength');
    logger.i('  mapUsers    : $mapUsersLength');
    logger.i('  markers     : $markersLength');
    logger.i('  interacted  : $interactedCount');
    logger.i('  skip        : $skip');
    logger.i('  hasMore     : $hasMore');
    logger.i('  cardIndex   : $currentCardIndex');
  }

  static void warn(String msg) => logger.w('  ⚠️  $msg');
  static void info(String msg) => logger.i('  ℹ️  $msg');
  static void error(String msg) => logger.e('  ❌ $msg');
}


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
  int _consecutiveEmptyBatches = 0;
  static const int _maxEmptyBatches = 2;
  int _lastNonEmptySkip = 0;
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

  // Drives the "no more users" empty state in the UI
  final RxBool noMoreUsers = false.obs;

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
    _PaginationLog.reset();
    init();
    super.onInit();
  }

  init() async {
    await _loadUsers();
    await _initializeMap();
    await initNotification();
    // await _checkForAppUpdate();
  }

  void refreshData() {
    if (!isFeedLoading.value && feedUsers.isEmpty) {
      _loadUsers();
    }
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
      CustomToastMessage.showToast(StrConst.homeTravelersUnderDev.tr, ToastType.info);
      return;
    }
    if (index == 5) {
      CustomToastMessage.showToast(StrConst.homePeopleNearbyUnderDev.tr, ToastType.info);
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
    pageController.animateToPage(index,
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);

    if (index == 1) {
      Future.delayed(const Duration(milliseconds: 500), _syncMapWithCurrentCard);
    }
  }

  void onPageChanged(int index) {
    hideUserCard();
    viewType.value = index;
    if (index == 1) {
      Future.delayed(const Duration(milliseconds: 500), _syncMapWithCurrentCard);
    }
  }

  void resetToListView() {
    showUserCard.value = false;
    selectedUser.value = null;
    selectedMarkerId.value = null;
    viewType.value = 0;
    if (pageController.hasClients) pageController.jumpToPage(0);
  }

  void applyFilters() {
    Get.back();
    _reloadAllUsers();
  }

  void recenter() {
    mapController?.animateCamera(CameraUpdate.newLatLngZoom(currentLatLng.value, 13));
  }

  void onCameraMove(CameraPosition position) {
    currentZoom.value = position.zoom;
  }

  Future<void> zoomInAtTap(LatLng target) async {
    if (mapController == null) return;
    const double zoomStep = 1.8;
    const double maxZoom = 18.0;
    final double newZoom = (currentZoom.value + zoomStep).clamp(currentZoom.value, maxZoom);
    await mapController!.animateCamera(
      CameraUpdate.newCameraPosition(CameraPosition(target: target, zoom: newZoom)),
    );
  }

  void hideUserCard() async {
    showUserCard.value = false;
    selectedUser.value = null;
    selectedMarkerId.value = null;

    final updatedMarkers = <Marker>{};
    for (final user in mapUsers) {
      final icon = await _createProfileMarker(profileImageUrl: user.image, isSelected: false);
      updatedMarkers.add(Marker(
        markerId: MarkerId(user.id),
        position: user.latLng,
        icon: icon,
        anchor: const Offset(0.5, 1.0),
        consumeTapEvents: true,
        onTap: () => _onMarkerTapped(user),
      ));
    }
    markers.value = updatedMarkers;
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    Future.delayed(const Duration(milliseconds: 500), () {
      isMapLoading.value = false;
    });
  }

  // ─────────────────────────────────────────────
  // SWIPE HANDLER — fully logged
  // ─────────────────────────────────────────────
  //
  // DESIGN: We always remove the swiped card from feedUsers immediately.
  // This keeps currentCardIndex permanently at 0 (always showing index 0
  // of remaining cards) so the swiper never has stale cards to re-render.
  //
  bool onCardSwiped(int previousIndex, int? currentIndex, CardSwiperDirection direction) {
    // ── Programmatic swipe (triggered by Close button → swiperController.swipe) ──
    // The card was already "acted on" (reject API called), just clean it up.
    if (isProgrammaticSwipe.value && pendingRemovalUserId.value.isNotEmpty) {
      final userId = pendingRemovalUserId.value;

      _PaginationLog.onSwipe(
        swipeNumber: previousIndex,
        previousIndex: previousIndex,
        currentIndex: currentIndex,
        direction: direction.name,
        isProgrammatic: true,
        feedLength: feedUsers.length,
        remaining: feedUsers.length - 1, // about to remove 1
        hasMore: hasMoreUsers.value,
        willTriggerLoad: false,
        removedUserId: userId,
      );

      _PaginationLog.info('Programmatic swipe — removing user $userId from feed/map/markers');

      feedUsers.removeWhere((user) => user.id.toString() == userId);
      mapUsers.removeWhere((user) => user.id == userId);
      markers.removeWhere((marker) => marker.markerId.value == userId);

      isProgrammaticSwipe.value = false;
      pendingRemovalUserId.value = '';
      currentCardIndex.value = 0;

      _PaginationLog.feedState(
        label: 'After programmatic removal',
        feedLength: feedUsers.length,
        mapUsersLength: mapUsers.length,
        markersLength: markers.length,
        interactedCount: _interactedUserIds.length,
        skip: currentSkip.value,
        hasMore: hasMoreUsers.value,
        currentCardIndex: 0,
      );

      _checkAndLoadMore();
      return true;
    }

    // ── Manual swipe (user dragged the card) ──
    // Remove the card at previousIndex from feedUsers so it's gone for good.
    if (previousIndex < feedUsers.length) {
      final swipedUser = feedUsers[previousIndex];
      final userId = swipedUser.id.toString();

      final remaining = feedUsers.length - 1; // after removal
      final willTriggerLoad = remaining <= 3 && hasMoreUsers.value && !isLoadingInBackground.value;

      _PaginationLog.onSwipe(
        swipeNumber: previousIndex,
        previousIndex: previousIndex,
        currentIndex: 0, // always 0 after removal
        direction: direction.name,
        isProgrammatic: false,
        feedLength: feedUsers.length,
        remaining: remaining,
        hasMore: hasMoreUsers.value,
        willTriggerLoad: willTriggerLoad,
        removedUserId: userId,
      );

      feedUsers.removeAt(previousIndex);
      currentCardIndex.value = 0;

      _PaginationLog.feedState(
        label: 'After manual swipe removal',
        feedLength: feedUsers.length,
        mapUsersLength: mapUsers.length,
        markersLength: markers.length,
        interactedCount: _interactedUserIds.length,
        skip: currentSkip.value,
        hasMore: hasMoreUsers.value,
        currentCardIndex: 0,
      );
    } else {
      _PaginationLog.warn('previousIndex $previousIndex out of bounds (feedUsers: ${feedUsers.length})');
    }

    if (feedUsers.isEmpty) {
      _PaginationLog.warn('Feed is now empty after swipe');
      if (!hasMoreUsers.value) {
        // All done — show the empty state UI immediately
        noMoreUsers.value = true;
        _PaginationLog.info('noMoreUsers = true → empty state will render');
        _showNoMoreUsersToast();
      }
      // else: more are loading in background, UI shows loader
      return true;
    }

    _checkAndLoadMore();
    return true;
  }

  // ─────────────────────────────────────────────
  // CHECK AND LOAD MORE — logged
  // Since currentCardIndex is always 0 (we remove swiped cards),
  // "remaining" is simply feedUsers.length.
  // ─────────────────────────────────────────────
  void _checkAndLoadMore() {
    final remaining = feedUsers.length;
    final willLoad = remaining <= 3 && hasMoreUsers.value && !isLoadingInBackground.value;

    _PaginationLog.checkAndLoadMore(
      feedLength: feedUsers.length,
      currentCardIndex: 0,
      remaining: remaining,
      hasMore: hasMoreUsers.value,
      isLoadingInBackground: isLoadingInBackground.value,
      willLoad: willLoad,
    );

    if (willLoad) {
      _loadUsers(isPagination: true, silent: true);
    }

    if (remaining <= 0 && !hasMoreUsers.value) {
      noMoreUsers.value = true;
      Future.delayed(const Duration(milliseconds: 300), _showNoMoreUsersToast);
    }
  }

  Future<void> onTapUserHi(HomeFeedModel user) async {
    if (isRejectingUser.value) return;

    _PaginationLog.info('Say Hi tapped → userId: ${user.id} | "${user.fName}"');

    final chatModel = ChatModel(
      roomId: null,
      roomType: 1,
      name: '${user.fName} ${user.lName ?? ''}'.trim(),
      description: null,
      groupCoverImage: null,
      createdAt: DateTime.now().toIso8601String(),
      memberStatus: 1,
      lastMessageId: null,
      lastMessage: '',
      lastMessageType: 1,
      lastMessageTime: DateTime.now().toIso8601String(),
      lastSenderId: user.id,
      senderFName: user.fName,
      senderLName: user.lName,
      senderProfileImg: user.profileImg,
      unreadCount: 0,
      isSocketConnected: false,
      isOnlineStatus: 0,
      lastSeen: null,
      hometownCity: user.hometownCity,
      birthplaceCity: null,
      currentCity: user.currentCity,
      familyCity: null,
    );

    Get.toNamed(AppRoutes.chatRoomScr, arguments: chatModel)?.then((value) {
      if (value == true) {
        _PaginationLog.info('Returned from chat (value=true) → removing user ${user.id} from feed');
        _interactedUserIds.add(user.id);
        feedUsers.removeWhere((u) => u.id == user.id);
        mapUsers.removeWhere((u) => u.id == user.id.toString());
        markers.removeWhere((marker) => marker.markerId.value == user.id.toString());
        hideUserCard();
        _checkAndLoadMore();
      }
    });
  }

  Future<void> onTapUserClose(HomeFeedModel user) async {
    if (isRejectingUser.value) return;

    _PaginationLog.info('Close (reject) tapped → userId: ${user.id} | "${user.fName}"');

    try {
      isRejectingUser.value = true;
      final response = await homeRepo.rejectUserApi(targetUserId: user.id);

      if (response.isSuccess) {
        CustomToastMessage.showToast(response.message, ToastType.success);
        _interactedUserIds.add(user.id);
        _PaginationLog.info('Reject API success → triggering programmatic swipe left');
        await _removeCurrentCardWithAnimation(CardSwiperDirection.left, user.id);
      } else {
        _PaginationLog.error('Reject API failed: ${response.message}');
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      _PaginationLog.error('Exception in onTapUserClose: $e');
      CustomToastMessage.showToast('Failed to reject user', ToastType.error);
    } finally {
      isRejectingUser.value = false;
    }
  }

  Future<void> _removeCurrentCardWithAnimation(CardSwiperDirection direction, int userId) async {
    if (feedUsers.isEmpty) return;
    _PaginationLog.info('_removeCurrentCardWithAnimation → userId: $userId, direction: ${direction.name}');
    isProgrammaticSwipe.value = true;
    pendingRemovalUserId.value = userId.toString();
    swiperController.swipe(direction);
  }

  Future<void> buildUserMarkers() async {
    markers.clear();
    for (final user in mapUsers) {
      final icon = await _createProfileMarker(profileImageUrl: user.image, isSelected: false);
      markers.add(Marker(
        markerId: MarkerId(user.id),
        position: user.latLng,
        icon: icon,
        anchor: const Offset(0.5, 1.0),
        consumeTapEvents: true,
        onTap: () => _onMarkerTapped(user),
      ));
    }
    markers.refresh();
  }

  Future<BitmapDescriptor> _createProfileMarker({
    required String profileImageUrl,
    required bool isSelected,
  }) async {
    try {
      const double markerSize = 150;
      const double devicePixelRatio = 3.0;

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
      final img = await picture.toImage(markerSize.toInt(), markerSize.toInt());
      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);

      return BitmapDescriptor.bytes(
        byteData!.buffer.asUint8List(),
        width: (markerSize / devicePixelRatio),
        height: (markerSize / devicePixelRatio),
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
    final double imageRadius = markerSize * 0.27;

    final backgroundPaint = Paint()..color = Colors.grey[300]!..style = PaintingStyle.fill;
    canvas.drawCircle(imageCenter, imageRadius, backgroundPaint);

    final iconPaint = Paint()..color = Colors.grey[600]!..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(imageCenter.dx, imageCenter.dy - imageRadius * 0.2), imageRadius * 0.3, iconPaint);

    final bodyPath = Path();
    bodyPath.moveTo(imageCenter.dx - imageRadius * 0.5, imageCenter.dy + imageRadius * 0.75);
    bodyPath.lineTo(imageCenter.dx - imageRadius * 0.3, imageCenter.dy + imageRadius * 0.25);
    bodyPath.lineTo(imageCenter.dx + imageRadius * 0.3, imageCenter.dy + imageRadius * 0.25);
    bodyPath.lineTo(imageCenter.dx + imageRadius * 0.5, imageCenter.dy + imageRadius * 0.75);
    bodyPath.close();
    canvas.drawPath(bodyPath, iconPaint);

    final borderPaint = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 5;
    canvas.drawCircle(imageCenter, imageRadius, borderPaint);
  }

  void _drawMarkerPin(Canvas canvas, double size, Color pinColor) {
    final paint = Paint()..color = pinColor..style = PaintingStyle.fill;
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    final double circleRadius = size * 0.35;
    final Offset circleCenter = Offset(size / 2, size * 0.35);

    canvas.drawCircle(Offset(circleCenter.dx + 2, circleCenter.dy + 2), circleRadius, shadowPaint);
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
      url, maxWidth: 150, maxHeight: 150,
      errorListener: (exception) {
        logger.w('Image load error for URL: $url, Error: $exception');
      },
    );

    final completer = Completer<ImageInfo>();
    ImageStreamListener? listener;
    final stream = imageProvider.resolve(const ImageConfiguration(size: Size(100, 100)));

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
    final double imageRadius = markerSize * 0.27;

    final clipPath = Path()..addOval(Rect.fromCircle(center: imageCenter, radius: imageRadius));
    canvas.save();
    canvas.clipPath(clipPath);
    paintImage(
      canvas: canvas,
      rect: Rect.fromCircle(center: imageCenter, radius: imageRadius),
      image: profileImage,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
    );
    canvas.restore();

    final borderPaint = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 5;
    canvas.drawCircle(imageCenter, imageRadius, borderPaint);
  }

  void _onMarkerTapped(MapUser user) async {
    selectedMarkerId.value = user.id;
    selectedUser.value = user;
    showUserCard.value = true;

    final updatedMarkers = <Marker>{};
    for (final u in mapUsers) {
      final isSelected = u.id == user.id;
      final icon = await _createProfileMarker(profileImageUrl: u.image, isSelected: isSelected);
      updatedMarkers.add(Marker(
        markerId: MarkerId(u.id),
        position: u.latLng,
        icon: icon,
        anchor: const Offset(0.5, 1.0),
        consumeTapEvents: true,
        onTap: () => _onMarkerTapped(u),
      ));
    }
    markers.value = updatedMarkers;
  }

  Future<void> onTapMapUserHi() async {
    if (selectedUser.value == null || isRejectingUser.value) return;

    _PaginationLog.info('Map Say Hi tapped → userId: ${selectedUser.value!.id}');

    final currentUser = selectedUser.value;
    final chatModel = ChatModel(
      roomId: null,
      roomType: 1,
      name: '${currentUser?.name}'.trim(),
      description: null,
      groupCoverImage: null,
      createdAt: DateTime.now().toIso8601String(),
      memberStatus: 1,
      lastMessageId: null,
      lastMessage: '',
      lastMessageType: 1,
      lastMessageTime: DateTime.now().toIso8601String(),
      lastSenderId: int.parse(currentUser!.id),
      senderFName: currentUser.name,
      senderLName: currentUser.name,
      senderProfileImg: currentUser.image,
      unreadCount: 0,
      isSocketConnected: false,
      isOnlineStatus: 0,
      lastSeen: null,
      hometownCity: currentUser.hometownCity,
      birthplaceCity: null,
      currentCity: currentUser.currentCity,
      familyCity: null,
    );

    Get.toNamed(AppRoutes.chatRoomScr, arguments: chatModel)?.then((value) {
      if (value == true) {
        final currentUserId = selectedUser.value!.id;
        _PaginationLog.info('Map chat returned true → removing user $currentUserId');
        _interactedUserIds.add(int.parse(currentUserId));
        feedUsers.removeWhere((user) => user.id.toString() == currentUserId);
        mapUsers.removeWhere((user) => user.id == currentUserId);
        markers.removeWhere((marker) => marker.markerId.value == currentUserId);
        hideUserCard();
        _checkAndLoadMore();
      }
    });
  }

  Future<void> onTapMapUserClose() async {
    if (selectedUser.value == null || isRejectingUser.value) return;

    _PaginationLog.info('Map Close (reject) tapped → userId: ${selectedUser.value!.id}');

    try {
      isRejectingUser.value = true;
      final userId = int.parse(selectedUser.value!.id);
      final response = await homeRepo.rejectUserApi(targetUserId: userId);

      if (response.isSuccess) {
        CustomToastMessage.showToast(response.message, ToastType.success);
        final currentUserId = selectedUser.value!.id;
        _interactedUserIds.add(int.parse(currentUserId));
        feedUsers.removeWhere((user) => user.id.toString() == currentUserId);
        mapUsers.removeWhere((user) => user.id == currentUserId);
        markers.removeWhere((marker) => marker.markerId.value == currentUserId);
        hideUserCard();
        _checkAndLoadMore();
      } else {
        _PaginationLog.error('Map reject API failed: ${response.message}');
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      _PaginationLog.error('Exception in onTapMapUserClose: $e');
      CustomToastMessage.showToast('Failed to reject user', ToastType.error);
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
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      await Geolocator.requestPermission();
    }
    final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    currentLatLng.value = LatLng(position.latitude, position.longitude);
    if (mapController != null) {
      mapController!.animateCamera(CameraUpdate.newLatLngZoom(currentLatLng.value, 14));
    }
  }

  void _reloadAllUsers() {
    _PaginationLog.info('_reloadAllUsers called → resetting all state');
    currentSkip.value = 0;
    hasMoreUsers.value = true;
    currentCardIndex.value = 0;
    noMoreUsers.value = false;
    feedUsers.clear();
    _interactedUserIds.clear();
    _consecutiveEmptyBatches = 0;
    _lastNonEmptySkip = 0;
    _clearMapState();
    _loadUsers();
  }

  // ─────────────────────────────────────────────
  // LOAD USERS — core API call, fully logged
  // ─────────────────────────────────────────────
  Future<void> _loadUsers({bool isPagination = false, bool silent = false}) async {
    if ((!silent && isFeedLoading.value) || (silent && isLoadingInBackground.value)) {
      _PaginationLog.warn('_loadUsers skipped — already loading (silent: $silent)');
      return;
    }
    if (!hasMoreUsers.value && isPagination) {
      _PaginationLog.warn('_loadUsers skipped — no more users available');
      return;
    }

    try {
      if (silent) {
        isLoadingInBackground.value = true;
      } else {
        isFeedLoading.value = true;
        if (!isPagination) isMapLoading.value = true;
      }

      final queryParams = _buildQueryParams();

      // Extract only filter-relevant params for logging (not lat/lng noise)
      final filterParams = Map.of(queryParams)..remove('lat')..remove('lng')..remove('skip')..remove('limit');

      _PaginationLog.apiCallStart(
        skip: queryParams['skip'] as int,
        limit: queryParams['limit'] as int,
        isPagination: isPagination,
        silent: silent,
        currentFeedCount: feedUsers.length,
        interactedCount: _interactedUserIds.length,
        currentCardIndex: currentCardIndex.value,
        extraParams: filterParams.isEmpty ? null : filterParams,
      );

      final ApiResponse response = await homeRepo.getFeedListApi(queryParams: queryParams);

      if (response.isSuccess && response.data != null) {
        await _processResponse(response.data, isPagination);
      } else {
        _PaginationLog.error('API response failed: ${response.message}');
        if (!silent) CustomToastMessage.showToast(response.message, ToastType.error);
        if (isPagination) hasMoreUsers.value = false;
      }
    } catch (e) {
      _PaginationLog.error('Exception in _loadUsers: $e');
      if (isPagination) hasMoreUsers.value = false;
    } finally {
      if (silent) {
        isLoadingInBackground.value = false;
      } else {
        isFeedLoading.value = false;
        if (!isPagination) isMapLoading.value = false;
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

  // ─────────────────────────────────────────────
  // PROCESS RESPONSE — logged in detail
  // ─────────────────────────────────────────────
  Future<void> _processResponse(dynamic data, bool isPagination) async {
    if (data is! List) {
      _PaginationLog.error('Invalid response format: expected List, got ${data.runtimeType}');
      CustomToastMessage.showToast(StrConst.homeInvalidResponseFormat.tr, ToastType.error);
      return;
    }

    final List<HomeFeedModel> allFromApi = (data as List)
        .map((json) => HomeFeedModel.fromJson(json))
        .toList();

    final List<HomeFeedModel> allNewUsers = allFromApi
        .where((user) => user.fName.isNotEmpty && user.age != null && user.age! > 0)
        .toList();

    final int invalidCount = allFromApi.length - allNewUsers.length;

    final List<HomeFeedModel> newUsers = allNewUsers
        .where((user) => !_interactedUserIds.contains(user.id))
        .toList();

    final int alreadyInteracted = allNewUsers.length - newUsers.length;

    _PaginationLog.info(
      'Raw API count: ${allFromApi.length} | Invalid(no name/age): $invalidCount | Already interacted: $alreadyInteracted | Usable: ${newUsers.length}',
    );

    if (isPagination) {
      if (allNewUsers.isEmpty) {
        _PaginationLog.info('Pagination complete — backend returned 0 valid users');
        hasMoreUsers.value = false;

        _PaginationLog.apiCallResult(
          totalFromApi: allFromApi.length,
          afterFilterCount: 0,
          addedToFeed: 0,
          duplicatesSkipped: 0,
          alreadyInteracted: 0,
          newSkip: currentSkip.value,
          hasMore: false,
        );

        if (feedUsers.isEmpty) _showNoMoreUsersToast();
      } else if (newUsers.isEmpty && allNewUsers.isNotEmpty) {
        _PaginationLog.warn(
          'All ${allNewUsers.length} from this batch already interacted → fetching next batch (skip: ${currentSkip.value} → ${currentSkip.value + allNewUsers.length})',
        );
        currentSkip.value += allNewUsers.length;

        _PaginationLog.apiCallResult(
          totalFromApi: allFromApi.length,
          afterFilterCount: allNewUsers.length,
          addedToFeed: 0,
          duplicatesSkipped: 0,
          alreadyInteracted: alreadyInteracted,
          newSkip: currentSkip.value,
          hasMore: allNewUsers.length >= pageLimit,
        );

        if (allNewUsers.length < pageLimit) {
          hasMoreUsers.value = false;
          _showNoMoreUsersToast();
        } else {
          _loadUsers(isPagination: true, silent: true);
        }
        return;
      } else {
        final existingIds = feedUsers.map((u) => u.id).toSet();
        final trulyNewUsers = newUsers.where((u) => !existingIds.contains(u.id)).toList();
        final duplicatesInFeed = newUsers.length - trulyNewUsers.length;

        if (duplicatesInFeed > 0) {
          _PaginationLog.warn(
            '$duplicatesInFeed users already in feedUsers list — possible duplicate batch',
          );
          for (final u in newUsers.where((u) => existingIds.contains(u.id))) {
            _PaginationLog.duplicateDetected(userId: u.id.toString(), source: '_processResponse pagination');
          }
        }

        feedUsers.addAll(trulyNewUsers);
        currentSkip.value += allNewUsers.length;

        _PaginationLog.apiCallResult(
          totalFromApi: allFromApi.length,
          afterFilterCount: allNewUsers.length,
          addedToFeed: trulyNewUsers.length,
          duplicatesSkipped: duplicatesInFeed,
          alreadyInteracted: alreadyInteracted,
          newSkip: currentSkip.value,
          hasMore: allNewUsers.length >= pageLimit,
        );

        _PaginationLog.feedState(
          label: 'After pagination add',
          feedLength: feedUsers.length,
          mapUsersLength: mapUsers.length,
          markersLength: markers.length,
          interactedCount: _interactedUserIds.length,
          skip: currentSkip.value,
          hasMore: hasMoreUsers.value,
          currentCardIndex: currentCardIndex.value,
        );

        if (allNewUsers.length < pageLimit) {
          hasMoreUsers.value = false;
        }

        if (trulyNewUsers.isEmpty && hasMoreUsers.value) {
          _consecutiveEmptyBatches++;
          _PaginationLog.warn(
            'Empty useful batch #$_consecutiveEmptyBatches / $_maxEmptyBatches',
          );

          if (_consecutiveEmptyBatches >= _maxEmptyBatches) {
            _PaginationLog.warn('Hit max empty batches limit → stopping pagination');
            hasMoreUsers.value = false;
            _consecutiveEmptyBatches = 0;
            _lastNonEmptySkip = 0;
            Future.delayed(const Duration(milliseconds: 300), _showNoMoreUsersToast);
            return;
          }

          isLoadingInBackground.value = false;
          await Future.delayed(const Duration(milliseconds: 100));
          _loadUsers(isPagination: true, silent: true);
          return;
        }

        _consecutiveEmptyBatches = 0;
        _lastNonEmptySkip = currentSkip.value;

        await _addUsersToMap(trulyNewUsers);
      }
    } else {
      // Initial load
      if (allNewUsers.isEmpty) {
        _PaginationLog.info('Initial load — no valid users from API');
        hasMoreUsers.value = false;
        feedUsers.clear();

        _PaginationLog.apiCallResult(
          totalFromApi: allFromApi.length,
          afterFilterCount: 0,
          addedToFeed: 0,
          duplicatesSkipped: 0,
          alreadyInteracted: 0,
          newSkip: 0,
          hasMore: false,
        );
      } else {
        feedUsers.value = newUsers;
        currentSkip.value = allNewUsers.length;

        _PaginationLog.apiCallResult(
          totalFromApi: allFromApi.length,
          afterFilterCount: allNewUsers.length,
          addedToFeed: newUsers.length,
          duplicatesSkipped: 0,
          alreadyInteracted: alreadyInteracted,
          newSkip: currentSkip.value,
          hasMore: allNewUsers.length >= pageLimit,
        );

        _PaginationLog.feedState(
          label: 'After initial load',
          feedLength: feedUsers.length,
          mapUsersLength: mapUsers.length,
          markersLength: markers.length,
          interactedCount: _interactedUserIds.length,
          skip: currentSkip.value,
          hasMore: hasMoreUsers.value,
          currentCardIndex: currentCardIndex.value,
        );

        if (allNewUsers.length < pageLimit) {
          hasMoreUsers.value = false;
        }

        if (newUsers.isEmpty && allNewUsers.isNotEmpty) {
          _PaginationLog.warn('Initial batch all interacted → loading next');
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

        final icon = await _createProfileMarker(profileImageUrl: imageUrl, isSelected: false);
        markers.add(Marker(
          markerId: MarkerId(user.id.toString()),
          position: LatLng(user.lat!, user.long!),
          icon: icon,
          anchor: const Offset(0.5, 1.0),
          consumeTapEvents: true,
          onTap: () => _onMarkerTapped(mapUser),
        ));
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
      if (mapController != null) _animateCameraToMarkers();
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
      await mapController!.animateCamera(CameraUpdate.newLatLngZoom(mapUsers.first.latLng, 15));
    } else {
      final bounds = _calculateBounds(mapUsers.map((u) => u.latLng).toList());
      await mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
    }
  }

  LatLngBounds _calculateBounds(List<LatLng> positions) {
    if (positions.isEmpty) {
      return LatLngBounds(southwest: currentLatLng.value, northeast: currentLatLng.value);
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
    if (feedUsers.isEmpty || currentCardIndex.value >= feedUsers.length) return;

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
        final icon = await _createProfileMarker(profileImageUrl: user.image, isSelected: isSelected);
        updatedMarkers.add(Marker(
          markerId: MarkerId(user.id),
          position: user.latLng,
          icon: icon,
          anchor: const Offset(0.5, 1.0),
          consumeTapEvents: true,
          onTap: () => _onMarkerTapped(user),
        ));
      }
      markers.value = updatedMarkers;
      mapController?.animateCamera(CameraUpdate.newLatLngZoom(mapUser.latLng, 15));
    }
  }

  void _showNoMoreUsersToast() {
    final filterName = _getFilterName();
    CustomToastMessage.showToast(
      filterName.isEmpty ? StrConst.homeNoMoreUsers.tr : StrConst.homeNoMoreUsersInFilter.tr,
      ToastType.info,
    );
  }

  String _getFilterName() {
    switch (selectedFilter.value) {
      case 0: return StrConst.homeInSameCity.tr;
      case 1: return StrConst.homeInSameState.tr;
      case 2: return StrConst.homeInSameCountry.tr;
      case 3: return StrConst.homeInNewArrivals.tr;
      default: return '';
    }
  }

  Future<void> _checkForAppUpdate() async {
    try {
      UpdateStatus status = await remoteConfigService.checkForUpdate();
      logger.i("Update Status: $status");
      if (status == UpdateStatus.forceUpdate) {
        await _showUpdateDialog(true);
      } else if (status == UpdateStatus.updateAvailable) {
        _showUpdateDialog(false);
      }
    } catch (e, t) {
      logger.e("Error checking for update: $e\n$t");
    }
  }

  Future<void> _showUpdateDialog(bool isForceUpdate) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (Get.context != null) {
      await showDialog(
        context: Get.context!,
        barrierDismissible: !isForceUpdate,
        builder: (context) => UpdateDialog(isForceUpdate: isForceUpdate),
      );
    }
  }
}