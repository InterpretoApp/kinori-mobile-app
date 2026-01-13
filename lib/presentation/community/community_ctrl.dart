import 'package:get/get.dart';

import '../../data/models/community_model.dart';

class CommunityCtrl extends GetxController {
  final communities = <CommunityModel>[
    CommunityModel(
      image:
      'https://images.unsplash.com/photo-1508057198894-247b23fe5ade',
      title: 'People from Lagos in Orlando',
      members: '12,450',
      description:
      'Connecting the Indian diaspora across the five boroughs. Share culture, food, and stories.',
    ),
    CommunityModel(
      image:
      'https://images.unsplash.com/photo-1507525428034-b723cf961d3e',
      title: 'Brazilians in California',
      members: '8,900',
      description:
      'A community for Brazilians living the California dream, from samba to surfing.',
    ),
  ];
}
