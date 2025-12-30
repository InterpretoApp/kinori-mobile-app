import 'package:get/get.dart';
import 'package:flutter_kinori/presentation/splash_scr/splash_ctrl.dart';

class SplashBinding extends Bindings {

  @override
  void dependencies() {
    Get.lazyPut(() => SplashCtrl(),);
  }

}