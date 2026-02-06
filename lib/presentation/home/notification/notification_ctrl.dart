import 'package:get/get.dart';

import '../../../core/constants/api_response_constants.dart';
import '../../../core/utils/logger.dart';
import '../../../data/models/notification_model.dart';
import '../../../domain/repositories/notification_repo.dart';
import '../../utils/custom_toast_and_loader_component.dart';
import '../../utils/date_time_helper.dart';
import '../../utils/toast_view.dart';

class NotificationCtrl extends GetxController {
  final NotificationRepo notificationRepo;

  NotificationCtrl(this.notificationRepo);

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;
  final RxInt currentOffset = 0.obs;
  final RxInt unreadCount = 0.obs;
  final int pageLimit = 20;
  bool _hasMarkedAsRead = false;

  @override
  void onInit() {
    super.onInit();
    fetchNotificationCounts();
  }

  @override
  void onReady() {
    super.onReady();
    fetchNotificationCounts();
  }

  Future<void> fetchNotificationCounts() async {
    try {
      final ApiResponse response = await notificationRepo.getNotificationCounts();

      if (response.isSuccess && response.data != null) {
        unreadCount.value = response.data['unread_count'] ?? response.data['unread'] ?? 0;
        logger.i('Notification unread count: ${unreadCount.value}');
      }
    } catch (e) {
      logger.e('Error fetching notification counts: $e');
    }
  }

  void incrementUnreadCount() {
    unreadCount.value++;
    logger.i('Notification count incremented to: ${unreadCount.value}');
  }

  Future<void> _loadNotifications({bool isPagination = false}) async {
    if (isLoading.value || (isLoadingMore.value && isPagination)) return;
    if (!hasMore.value && isPagination) return;

    try {
      if (isPagination) {
        isLoadingMore.value = true;
      } else {
        isLoading.value = true;
        currentOffset.value = 0;
        hasMore.value = true;
      }

      final queryParams = <String, dynamic>{
        'limit': pageLimit,
        'offset': currentOffset.value,
      };

      final ApiResponse response = await notificationRepo.getNotifications(
        queryParams: queryParams,
      );

      if (response.isSuccess && response.data != null) {
        final notificationsData = response.data['notifications'];

        if (notificationsData is List) {
          final List<NotificationModel> newNotifications = notificationsData
              .map((json) => NotificationModel.fromJson(json))
              .toList();

          if (newNotifications.isEmpty) {
            hasMore.value = false;
          } else {
            if (isPagination) {
              notifications.addAll(newNotifications);
            } else {
              notifications.value = newNotifications;
            }
            currentOffset.value += newNotifications.length;

            if (newNotifications.length < pageLimit) {
              hasMore.value = false;
            }
          }
        }
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      logger.e('Error loading notifications: $e');
      CustomToastMessage.showToast(
        'Failed to load notifications',
        ToastType.error,
      );
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> markAllAsReadOnEnter() async {
    if (unreadCount.value == 0 || _hasMarkedAsRead) return;

    try {
      await Future.delayed(Duration(milliseconds: 500));

      final ApiResponse response = await notificationRepo.markAllNotificationsAsRead();

      if (response.isSuccess) {
        _hasMarkedAsRead = true;

        for (var i = 0; i < notifications.length; i++) {
          final notification = notifications[i];
          if (notification.status == 0) {
            notifications[i] = NotificationModel(
              id: notification.id,
              userId: notification.userId,
              title: notification.title,
              message: notification.message,
              type: notification.type,
              typeId: notification.typeId,
              payload: notification.payload,
              status: 1,
              createdAt: notification.createdAt,
              updatedAt: notification.updatedAt,
            );
          }
        }
        notifications.refresh();
        unreadCount.value = 0;
      }
    } catch (e) {
      logger.e('Error marking all as read on enter: $e');
    }
  }

  Future<void> deleteNotification(int notificationId) async {
    try {
      final deletedNotification = notifications.firstWhereOrNull(
            (n) => n.id == notificationId,
      );

      final ApiResponse response = await notificationRepo.deleteNotification(
        notificationId: notificationId,
      );

      if (response.isSuccess) {
        notifications.removeWhere((n) => n.id == notificationId);

        if (deletedNotification != null && deletedNotification.status == 0) {
          unreadCount.value = (unreadCount.value - 1).clamp(0, 999);
        }

        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      logger.e('Error deleting notification: $e');
      CustomToastMessage.showToast(
        'Failed to delete notification',
        ToastType.error,
      );
    }
  }

  void loadMore() {
    _loadNotifications(isPagination: true);
  }

  Future<void> refresh() async {
    currentOffset.value = 0;
    hasMore.value = true;
    notifications.clear();
    _hasMarkedAsRead = false;
    await _loadNotifications();
    await fetchNotificationCounts();
  }

  Future<void> loadNotificationsOnScreenOpen() async {
    _hasMarkedAsRead = false;
    await _loadNotifications();
  }

  Map<String, List<NotificationModel>> groupedNotifications() {
    final Map<String, List<NotificationModel>> grouped = {};

    for (final n in notifications) {
      final groupKey = DateTimeHelper.formatGroupDate(n.createdAt);

      grouped.putIfAbsent(groupKey, () => []);
      grouped[groupKey]!.add(n);
    }
    return grouped;
  }
}