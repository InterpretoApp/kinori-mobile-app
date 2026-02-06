import 'package:flutter_kinori/domain/repositories/user_repo.dart';
import 'package:get/get.dart';

import '../../../core/utils/logger.dart';
import '../../../data/models/user_model.dart';
import '../../utils/custom_toast_and_loader_component.dart';
import '../../utils/toast_view.dart';

class OtherUserProfileCtrl extends GetxController {
  final UserRepo userRepo;

  OtherUserProfileCtrl({required this.userRepo});

  final Rx<UserModel?> otherUser = Rx<UserModel?>(null);
  final RxBool isLoading = true.obs;

  late final int userId;

  @override
  void onInit() {
    super.onInit();
    userId = Get.arguments;
    getUserDetails();
  }

  Future<void> getUserDetails() async {
    try {
      isLoading(true);

      final response = await userRepo.getUserById(userId: userId);

      if (response.isSuccess) {
        otherUser.value = UserModel.fromJson(response.data);
      } else {
        throw response.message;
      }
    } catch (e, stackTrace) {
     // CustomToastMessage.showToast('Failed to load user data', ToastType.error);
      logger.e(e.toString(), stackTrace);
    } finally {
      isLoading(false);
    }
  }
}
