import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:get/get.dart';
import 'package:flutter_kinori/presentation/home/home_ctrl.dart';

class HomeScr extends StatelessWidget {
  HomeScr({super.key});

  final HomeCtrl c = Get.find<HomeCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(body: Center(child: Text('Home Screen')));
  }
}
