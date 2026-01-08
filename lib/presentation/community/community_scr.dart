import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/main_scaffold.dart';
import 'community_ctrl.dart';

class CommunityScr extends StatelessWidget {
  CommunityScr({super.key});

  final CommunityCtrl c = Get.find<CommunityCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(body: Center(child: Text('Under development')));
  }
}
