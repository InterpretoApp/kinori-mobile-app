/*class CommunityModel {
  final String image;
  final String title;
  final String members;
  final String description;

  CommunityModel({
    required this.image,
    required this.title,
    required this.members,
    required this.description,
  });
}*/
class CommunityModel {
  final int communityId;
  final String name;
  final String? description;
  final String? groupCoverImage;
  final String autoCriteria;
  final String createdAt;
  final int memberCount;

  CommunityModel({
    required this.communityId,
    required this.name,
    this.description,
    this.groupCoverImage,
    required this.autoCriteria,
    required this.createdAt,
    required this.memberCount,
  });

  factory CommunityModel.fromJson(Map<String, dynamic> json) {
    return CommunityModel(
      communityId: json['community_id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      groupCoverImage: json['group_cover_image'],
      autoCriteria: json['auto_criteria'] ?? '',
      createdAt: json['created_at'] ?? '',
      memberCount: json['member_count'] ?? 0,
    );
  }

  String get title => name;

  String get image => groupCoverImage ?? '';

  String get members => memberCount.toString();

  String get communityDescription => description ?? '';
}