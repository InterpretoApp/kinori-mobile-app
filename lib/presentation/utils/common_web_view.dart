import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/constants/string_constants.dart';
import 'main_scaffold.dart';

class CommonWebView extends StatelessWidget {
  final String url;
  final String title;

  const CommonWebView({super.key, required this.url, required this.title});

  @override
  Widget build(BuildContext context) {
    final webViewController = WebViewController();
    final isLoading = true.obs;

    webViewController
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => isLoading.value = true,
          onPageFinished: (_) async {
            isLoading.value = false;
          },
          onWebResourceError: (_) => isLoading.value = false,
        ),
      );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      webViewController.loadRequest(Uri.parse(url));
    });

    return MainScaffold(
     appBar: AppBar(leading: const CommonBackButton().paddingAll(12), title: Text(title.tr), centerTitle: true,),
      body: SafeArea(
        child: Column(
          children: [
            // 50.h.verticalSpace,
            // /// Back Button
            // Align(alignment: Alignment.centerLeft, child: CommonBackButton()),
            // 20.h.verticalSpace,
            // /// Title
            // Align(
            //   alignment: Alignment.center,
            //   child: Text(
            //     title.tr,
            //     textAlign: TextAlign.center,
            //     style: context.textTheme.headlineMedium?.copyWith(
            //       fontWeight: FontWeight.w700,
            //     ),
            //   ),
            // ),
            //
            // 5.h.verticalSpace,

            Expanded(
              child: Stack(
                children: [
                  WebViewWidget(controller: webViewController),
                  Obx(
                    () => isLoading.value
                        ? Container(
                            color: Colors.white,
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryColor,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
