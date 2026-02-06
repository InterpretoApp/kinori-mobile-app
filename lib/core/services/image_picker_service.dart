import 'dart:io';

import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';

import '../constants/string_constants.dart';

class ImagePickerService {
  ImagePickerService._privateConstructor();
  static final ImagePickerService instance = ImagePickerService._privateConstructor();

  final ImagePicker _picker = ImagePicker();

  Future<File?> pickImage({
    required ImageSource source,
    bool enableCrop = true,
    CropStyle cropStyle = CropStyle.circle, // We keep this for convenience
    CropAspectRatio? aspectRatio,
  }) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1000,
        maxHeight: 1000,
      );

      if (pickedFile == null) return null;

      if (!enableCrop) {
        return File(pickedFile.path);
      }

      final CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: aspectRatio ?? const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: Colors.deepOrange,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
            cropStyle: cropStyle,
          ),
          IOSUiSettings(
            title: 'Crop Image',
            cropStyle: cropStyle,
            resetAspectRatioEnabled: false,
            aspectRatioLockEnabled: true,
          ),
          // Optional: WebUiSettings if you support web
          // Web doesn't have cropStyle (uses cropperjs which supports circle via options)
        ],
      );

      if (croppedFile == null) return null;

      return File(croppedFile.path);
    } catch (e) {
      debugPrint('ImagePickerService error: $e');
      return null;
    }
  }

  Future<File?> pickImageWithChoice({
    BuildContext? context,
    bool enableCrop = true,
    CropStyle cropStyle = CropStyle.circle,
  }) async {
    if (context == null) return null;

    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      backgroundColor: AppColors.dialogBgColor,
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.primaryColor,),
              title: Text(
                StrConst.chatChooseFromGallery.tr,
                style: Get.context!.textTheme.titleSmall,
              ),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primaryColor),
              title: Text(
                StrConst.chatTakePhoto.tr,
                style: Get.context!.textTheme.titleSmall,
              ),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.cancel, color: AppColors.primaryColor),
              title: Text(
                StrConst.cancel.tr,
                style: Get.context!.textTheme.titleSmall,
              ),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ).paddingAll(20),
      ),
    );

    if (source == null) return null;

    return pickImage(
      source: source,
      enableCrop: enableCrop,
      cropStyle: cropStyle,
    );
  }
}