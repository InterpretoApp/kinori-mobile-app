import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/profile/pages/location_and_address/address/address_scr.dart';
import 'package:flutter_kinori/presentation/profile/pages/location_and_address/edit_location_and_address_ctrl.dart';
import 'package:flutter_kinori/presentation/profile/pages/location_and_address/location/location_scr.dart';
import 'package:get/get.dart';

class EditLocationAndAddressScr extends StatelessWidget {
   EditLocationAndAddressScr({super.key});

  final EditLocationAndAddressCtrl c = Get.find<EditLocationAndAddressCtrl>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: c.pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: c.onPageChanged,
        children: [
          EditLocationScr(),
          EditAddressScr(),
        ],
      ),
    );
  }
}


