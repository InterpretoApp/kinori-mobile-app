import 'dart:convert';

HomeFeedModel homeFeedModelFromJson(String str) =>
    HomeFeedModel.fromJson(json.decode(str));

String homeFeedModelToJson(HomeFeedModel data) =>
    json.encode(data.toJson());

class HomeFeedModel {
  final int id;
  final String fName;
  final String? lName;
  final String profileImg;
  final int? age;
  final String? shortIntro;
  final int isVerified;
  final int isVerifiedOrigin;
  final String createdAt;
  final double lat;
  final double long;
  final String? address;
  final int isNewHere;

  final String? hometownCity;
  final String? birthplaceCity;
  final String? currentCity;
  final String? familyCity;
  final double? distanceKm;

  const HomeFeedModel({
    this.id = 0,
    this.fName = '',
    this.lName,
    this.profileImg = '',
    this.age,
    this.shortIntro,
    this.isVerified = 0,
    this.isVerifiedOrigin = 0,
    this.createdAt = '',
    this.lat = 0.0,
    this.long = 0.0,
    this.address,
    this.isNewHere = 0,
    this.hometownCity,
    this.birthplaceCity,
    this.currentCity,
    this.familyCity,
    this.distanceKm,
  });

  factory HomeFeedModel.fromJson(Map<String, dynamic> json) {
    return HomeFeedModel(
      id: json['id'] ?? 0,
      fName: json['f_name'] ?? '',
      lName: json['l_name'],
      profileImg: json['profile_img'] ?? '',
      age: json['age'],
      shortIntro: json['short_intro'],
      isVerified: json['is_verified'] ?? 0,
      isVerifiedOrigin: json['is_verified_origin'] ?? 0,
      createdAt: json['created_at'] ?? '',
      lat: (json['lat'] ?? 0).toDouble(),
      long: (json['long'] ?? 0).toDouble(),
      address: json['address'],
      isNewHere: json['is_new_here'] ?? 0,
      hometownCity: json['hometown_city'],
      birthplaceCity: json['birthplace_city'],
      currentCity: json['current_city'],
      familyCity: json['family_city'],
      distanceKm: json['distance_km'] != null
          ? (json['distance_km'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'f_name': fName,
    'l_name': lName,
    'profile_img': profileImg,
    'age': age,
    'short_intro': shortIntro,
    'is_verified': isVerified,
    'is_verified_origin': isVerifiedOrigin,
    'created_at': createdAt,
    'lat': lat,
    'long': long,
    'address': address,
    'is_new_here': isNewHere,
    'hometown_city': hometownCity,
    'birthplace_city': birthplaceCity,
    'current_city': currentCity,
    'family_city': familyCity,
    'distance_km': distanceKm,
  };

  String get fullName =>
      [fName, lName].where((e) => e != null && e!.isNotEmpty).join(' ');

  String? get formattedDistance =>
      distanceKm != null ? '${distanceKm!.toStringAsFixed(1)} km' : null;
}
