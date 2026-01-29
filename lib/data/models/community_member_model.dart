class CommunityMemberModel {
  final int id;
  final String firstName;
  final String? lastName;
  final String? profileImage;
  final int role;
  final String joinedAt;

  CommunityMemberModel({
    required this.id,
    required this.firstName,
    this.lastName,
    this.profileImage,
    required this.role,
    required this.joinedAt,
  });

  factory CommunityMemberModel.fromJson(Map<String, dynamic> json) {
    return CommunityMemberModel(
      id: json['id'] ?? 0,
      firstName: json['f_name'] ?? '',
      lastName: json['l_name'],
      profileImage: json['profile_img'],
      role: json['role'] ?? 1,
      joinedAt: json['joined_at'] ?? '',
    );
  }

  String get fullName {
    if (lastName != null && lastName!.isNotEmpty) {
      return '$firstName $lastName';
    }
    return firstName;
  }

  bool get isOwner => role == 3;
  bool get isAdmin => role == 2;
  bool get isMember => role == 1;
}