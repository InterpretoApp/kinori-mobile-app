import 'package:get/get.dart';

import '../../../core/constants/api_response_constants.dart';
import '../../../core/utils/logger.dart';
import '../../../data/models/notification_model.dart';
import '../../../domain/repositories/home_repo.dart';
import '../../utils/custom_toast_and_loader_component.dart';
import '../../utils/date_time_helper.dart';
import '../../utils/toast_view.dart';

class NotificationCtrl extends GetxController {
  final HomeRepo homeRepo;

  NotificationCtrl(this.homeRepo);

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;
  final RxInt currentOffset = 0.obs;
  final int pageLimit = 20;

  @override
  void onInit() {
    _loadNotifications();
    super.onInit();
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

      final ApiResponse response = await homeRepo.getNotifications(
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
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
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

  void loadMore() {
    _loadNotifications(isPagination: true);
  }

  Future<void> refresh() async {
    currentOffset.value = 0;
    hasMore.value = true;
    notifications.clear();
    await _loadNotifications();
  }

  Map<String, List<NotificationModel>> groupedNotifications() {
    final Map<String, List<NotificationModel>> grouped = {};

    for (final n in notifications) {
      final group = DateTimeHelper.formatGroupDate(
        n.createdAt.toIso8601String(),
      );

      grouped.putIfAbsent(group, () => []);
      grouped[group]!.add(n);
    }
    return grouped;
  }
}