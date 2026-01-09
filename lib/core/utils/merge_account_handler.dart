import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/data/models/merge_account_model.dart';
import 'package:get/get.dart';

import '../../domain/repositories/auth_repo.dart';
import '../../presentation/utils/custom_toast_and_loader_component.dart';
import '../../presentation/utils/text_field_component.dart';
import '../../presentation/utils/toast_view.dart';

class MergeAccountHandler {
  final AuthRepo authRepo;
  final TextEditingController passwordCtrl;
  final FocusNode passwordFocus;

  MergeAccountHandler(this.authRepo, {required this.passwordCtrl, required this.passwordFocus});

  /// Entry point
  void handle({
    required String message,
    required MergeAccountInfo mergeInfo,
    required String email,
    required int currentLoginType,
    String? token, // google / apple token
    VoidCallback? onSuccess, // continue login
  }) {
    if (!mergeInfo.canMerge) {
      CustomToastMessage.showToast(message, ToastType.error);
      return;
    }

    _showMergeDialog(
      message: message,
      onYes: () {
        if (mergeInfo.needsPassword) {
          _showPasswordDialog(
            onConfirm: (password) {
              _merge(
                email: email,
                loginType: currentLoginType,
                password: password,
                token: token,
                onSuccess: onSuccess,
              );
            },
          );
        } else {
          _merge(
            email: email,
            loginType: currentLoginType,
            token: token,
            onSuccess: onSuccess,
          );
        }
      },
    );
  }

  /// Merge API call
  Future<void> _merge({
    required String email,
    required int loginType,
    String? password,
    String? token,
    VoidCallback? onSuccess,
  }) async {
    CustomLoaderMessage.showLoader(false);

    try {
      final body = {
        'email': email,
        'login_type': loginType,
        if (password != null) 'password': password,
        if (token != null) 'token': token,
      };

      final res = await authRepo.mergeAccountApi(data: body);

      CustomLoaderMessage.hideLoader();

      if (res.isSuccess) {
        CustomToastMessage.showToast(
          'Account merged successfully',
          ToastType.success,
        );
        onSuccess?.call();
      } else {
        CustomToastMessage.showToast(res.message, ToastType.error);
      }
    } catch (e) {
      CustomLoaderMessage.hideLoader();
      CustomToastMessage.showToast(e.toString(), ToastType.error);
    }
  }

  /// Merge confirmation dialog
  void _showMergeDialog({
    required String message,
    required VoidCallback onYes,
  }) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.dialogBgColor,
        title: const Text('Merge Account'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              onYes();
            },
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }

  /// Password dialog
  void _showPasswordDialog({
    required Function(String password) onConfirm,
  }) {
    // final passwordCtrl = TextEditingController();
    // final FocusNode passwordFocus = FocusNode();

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.dialogBgColor,
        title: const Text('Set Password'),
        content: SizedBox(
          height: 60,
          child: TextFieldComponent(
            passwordCtrl,
            isPassword: true,
            hintText: StrConst.passwordHint.tr, currentFocus: passwordFocus,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final password = passwordCtrl.text.trim();
              if (password.isEmpty) {
                CustomToastMessage.showToast(
                  'Password is required',
                  ToastType.error,
                );
                return;
              }
              Get.back();
              onConfirm(password);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
