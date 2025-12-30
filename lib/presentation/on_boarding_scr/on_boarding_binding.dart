import 'package:get/get.dart';
import 'package:flutter_kinori/presentation/on_boarding_scr/on_boarding_ctrl.dart';

class OnBoardingBinding extends Bindings {

  @override
  void dependencies() {
    Get.lazyPut(() => OnBoardingCtrl(),);
  }

}