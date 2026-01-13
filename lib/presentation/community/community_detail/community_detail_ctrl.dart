import 'package:get/get.dart';

import '../../../data/models/community_model.dart';

class CommunityDetailCtrl extends GetxController {
  late CommunityModel community;

  final admins = [
    'https://i.pravatar.cc/150?img=1',
    'https://i.pravatar.cc/150?img=2',
  ];

  final members = [
    MemberModel(
      name: 'Alina Rose',
      location: 'San Francisco, CA',
      image: 'https://i.pravatar.cc/150?img=5',
    ),
    MemberModel(
      name: 'David Chen',
      location: 'Austin, TX',
      image: 'https://i.pravatar.cc/150?img=6',
    ),
    MemberModel(
      name: 'Maria Garcia',
      location: 'Miami, FL',
      image: 'https://i.pravatar.cc/150?img=7',
    ),
  ];

  @override
  void onInit() {
    community = Get.arguments as CommunityModel;
    super.onInit();
  }
}

class MemberModel {
  final String name;
  final String location;
  final String image;

  MemberModel({
    required this.name,
    required this.location,
    required this.image,
  });
}
