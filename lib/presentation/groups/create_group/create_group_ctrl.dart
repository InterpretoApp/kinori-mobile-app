import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/domain/repositories/community_repo.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import '../../../core/services/image_picker_service.dart';
import '../../../core/utils/logger.dart';
import '../../../data/models/available_friends_model.dart';
import '../../utils/custom_toast_and_loader_component.dart';
import '../../utils/toast_view.dart';
import 'add_members_bottom_sheet.dart';

class CreateGroupCtrl extends GetxController {
  final CommunityRepo communityRepo;

  CreateGroupCtrl(this.communityRepo);

  final formKey = GlobalKey<FormState>();
  final groupNameCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();
  final FocusNode groupNameFocusNode = FocusNode();
  final FocusNode descriptionFocusNode = FocusNode();

  final Rx<String> groupImagePath = ''.obs;
  final RxBool requireApproval = false.obs;
  final RxList<AvailableFriend> selectedMembers = <AvailableFriend>[].obs;
  final RxBool isCreating = false.obs;

  @override
  void onInit() {
    super.onInit();
    _setupFieldListeners();
  }

  void _setupFieldListeners() {
    groupNameCtrl.addListener(() {
      if (formKey.currentState != null) {
        formKey.currentState!.validate();
      }
    });

    descriptionCtrl.addListener(() {
      if (formKey.currentState != null) {
        formKey.currentState!.validate();
      }
    });
  }

  @override
  void onClose() {
    groupNameCtrl.dispose();
    descriptionCtrl.dispose();
    groupNameFocusNode.dispose();
    descriptionFocusNode.dispose();
    super.onClose();
  }

  Future<void> selectGroupImage() async {
    final File? image = await ImagePickerService.instance.pickImageWithChoice(
      context: Get.context!,
      enableCrop: true,
      cropStyle: CropStyle.circle,
    );

    if (image != null) {
      groupImagePath.value = image.path;
    }
  }

  void toggleRequireApproval(bool value) {
    requireApproval.value = value;
  }

  void showAddMembersBottomSheet() {
    groupNameFocusNode.unfocus();
    descriptionFocusNode.unfocus();

    Get.bottomSheet(
      AddMembersBottomSheet(
        communityRepo: communityRepo,
        onMembersSelected: (members) => selectedMembers.value = members,
        existingMembers: selectedMembers.toList(),
      ),
      isScrollControlled: true,
      enableDrag: true,
      isDismissible: true,
    );
  }


  void removeMember(int memberId) {
    selectedMembers.removeWhere((member) => member.id == memberId);
  }

  Future<void> createGroup() async {
    if (!formKey.currentState!.validate()) return;

    if (groupNameCtrl.text.trim().isEmpty) {
      _showErrorToast(StrConst.groupNameRequired.tr);
      return;
    }

    if (descriptionCtrl.text.trim().isEmpty) {
      _showErrorToast(StrConst.groupDescriptionRequired.tr);
      return;
    }

    if (selectedMembers.isEmpty) {
      _showErrorToast(StrConst.communitySelectAtLeastOneMember.tr);
      return;
    }

    isCreating.value = true;

    try {
      final Map<String, dynamic> data = {
        'name': groupNameCtrl.text.trim(),
        'description': descriptionCtrl.text.trim(),
        'is_approval_required': requireApproval.value ? '1' : '0',
      };

      if (selectedMembers.isNotEmpty) {
        data['members'] = selectedMembers.map((member) => member.id).join(',');
      }

      File? imageFile;
      if (groupImagePath.value.isNotEmpty && !groupImagePath.value.startsWith('http')) {
        imageFile = File(groupImagePath.value);
      }

      final response = await communityRepo.createGroup(
        data: data,
        file: imageFile,
      );

      if (response.isSuccess) {
        _showSuccessToast(StrConst.groupCreatedSuccessfully.tr);
        _clearForm();
        Get.back(result: response.data);
      } else {
        _showErrorToast(response.message);
      }
    } catch (e) {
      logger.e('Create group error: $e');
      // _showErrorToast(StrConst.somethingWentWrong.tr);
    } finally {
      isCreating.value = false;
    }
  }

  void _clearForm() {
    groupNameCtrl.clear();
    descriptionCtrl.clear();
    groupImagePath.value = '';
    selectedMembers.clear();
    requireApproval.value = false;
  }

  void _showErrorToast(String message) {
    CustomToastMessage.showToast(message, ToastType.error);
  }

  void _showSuccessToast(String message) {
    CustomToastMessage.showToast(message, ToastType.success);
  }
}