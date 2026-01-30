class AvailableFriend {
  final int id;
  final String fName;
  final String? lName;
  final String profileImg;
  final String? shortIntro;

  AvailableFriend({
    required this.id,
    required this.fName,
    this.lName,
    required this.profileImg,
    this.shortIntro,
  });

  factory AvailableFriend.fromJson(Map<String, dynamic> json) {
    return AvailableFriend(
      id: json['id'] ?? 0,
      fName: json['f_name'] ?? '',
      lName: json['l_name'],
      profileImg: json['profile_img'] ?? '',
      shortIntro: json['short_intro'],
    );
  }

  String get fullName => lName != null ? '$fName $lName' : fName;
}