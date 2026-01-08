import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/main_scaffold.dart';
import 'groups_ctrl.dart';

class GroupsScr extends StatelessWidget {
  GroupsScr({super.key});

  final GroupsCtrl c = Get.find<GroupsCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(body: Center(child: Text('Under development')));
  }
}
