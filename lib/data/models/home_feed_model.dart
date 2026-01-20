import 'dart:convert';

HomeFeedModel homeFeedModelFromJson(String str) =>
    HomeFeedModel.fromJson(json.decode(str));

String homeFeedModelToJson(HomeFeedModel data) => json.encode(data.toJson());

class HomeFeedModel {
  int id;
  String fName;
  String lName;
  String profileImg;
  int age;
  String shortIntro;
  int isVerified;
  String createdAt;
  double lat;
  double long;
  String address;
  int isNewHere;

  HomeFeedModel({
    this.id = 0,
    this.fName = '',
    this.lName = '',
    this.profileImg = '',
    this.age = 0,
    this.shortIntro = '',
    this.isVerified = 0,
    this.createdAt = '',
    this.lat = 0.0,
    this.long = 0.0,
    this.address = '',
    this.isNewHere = 0,
  });

  factory HomeFeedModel.fromJson(Map<String, dynamic> json) => HomeFeedModel(
    id: json['id'] ?? 0,
    fName: json['f_name'] ?? '',
    lName: json['l_name'] ?? '',
    profileImg: json['profile_img'] ?? '',
    age: json['age'] ?? 0,
    shortIntro: json['short_intro'] ?? '',
    isVerified: json['is_verified'] ?? 0,
    createdAt: json['created_at'] ?? '',
    lat: (json['lat'] ?? 0).toDouble(),
    long: (json['long'] ?? 0).toDouble(),
    address: json['address'] ?? '',
    isNewHere: json['is_new_here'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'f_name': fName,
    'l_name': lName,
    'profile_img': profileImg,
    'age': age,
    'short_intro': shortIntro,
    'is_verified': isVerified,
    'created_at': createdAt,
    'lat': lat,
    'long': long,
    'address': address,
    'is_new_here': isNewHere,
  };
}
