

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import 'button_component.dart';

class UpdateDialog extends StatelessWidget {
  final bool isForceUpdate;

  static const String androidStoreUrl =
      'https://play.google.com/store/apps/details?id=com.kinori.app';
  static const String iosStoreUrl = 'https://apps.apple.com/app/id6746546533';

  const UpdateDialog({super.key, required this.isForceUpdate});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => !isForceUpdate,
      // Prevent dismissal if force update
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: EdgeInsets.symmetric(horizontal: 20),
        backgroundColor: AppColors.dialogBgColor,
        title: Text(
          isForceUpdate ? 'Update Required' : 'Update Available',
          style: context.textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          isForceUpdate
              ? 'This version is no longer supported. Please update to continue using the app.'
              : 'A new version of the app is available. Please update to get the latest features and improvements.',
          style: context.textTheme.bodyMedium?.copyWith(
            color: AppColors.subtitleColor,
          ),
        ),
        actions: [
          if (!isForceUpdate)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Later', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          SizedBox(
            width: 150,
            child: ButtonComponent(
             'Update Now',
              onBtnPressed: () => _launchStore(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchStore() async {
    String url = Platform.isAndroid ? androidStoreUrl : iosStoreUrl;

    final Uri uri = Uri.parse(url);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        print('Could not launch $url');
      }
    } catch (e) {
      print('Error launching store: $e');
    }
  }
}
