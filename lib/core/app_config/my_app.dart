import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_kinori/core/app_config/app_flavors.dart';
import 'package:flutter_kinori/core/routes/app_pages.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/core/theme/app_themes.dart';
import 'package:flutter_kinori/core/translations/localization.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context,designSize: const Size(375, 812));
    return GetMaterialApp(
      enableLog: true,
      debugShowCheckedModeBanner: false,
      themeMode: appThemes.themeMode,
      darkTheme: appThemes.darkTheme,
      navigatorKey: navigatorKey,
      theme: appThemes.lightTheme,
      getPages: AppPages.pages,
      title: flavors.title,
      translations: localizationService,
      defaultTransition: Transition.topLevel,
      scrollBehavior: const ScrollBehavior().copyWith(overscroll: false),
      initialRoute: AppRoutes.splashScr,
      fallbackLocale: localizationService.fallbackLocale,
      locale: localizationService.getCurrentLocale(),

      builder: (context, child) {

        final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
        double scale = isTablet ? 0.60 : 1.0;

        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
          ),
          child: child!,
        );
      },
    );
  }
}
