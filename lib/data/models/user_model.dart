// To parse this JSON data, do
//
//     final userModel = userModelFromJson(jsonString);

import 'dart:convert';

import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/core/utils/logger.dart';
import 'package:flutter_kinori/data/models/user_interests_model.dart';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {
  int id;
  String email;
  String fName;
  String? lName;
  String address;
  double lat;
  double long;
  int loginType;
  String shortIntro;
  String interestsId;
  int? currentAddressId;
  String langPreference;
  int role;
  String profileImg;
  int isOnboardingComplete;
  int status;
  String dob;
  int age;
  int preferredRadius;
  int isVerified;
  String hometownCity;
  String birthplaceCity;
  String currentCity;
  String familyCity;
  List<Addresses> addresses;
  List<UserInterestsModel> interests;
  List<MutualConnections> mutualConnections;
  UserAuth? userAuth;

  UserModel({
    this.id = 0,
    this.email = '',
    this.fName = '',
    this.lName,
    this.address = '',
    this.lat = 0.0,
    this.long = 0.0,
    this.loginType = 0,
    this.shortIntro = '',
    this.interestsId = '',
    this.currentAddressId,
    this.langPreference = '',
    this.role = 0,
    this.profileImg = '',
    this.isOnboardingComplete = 0,
    this.status = 0,
    this.dob = '',
    this.age = 0,
    this.preferredRadius = 0,
    this.isVerified = 0,
    this.hometownCity = '',
    this.birthplaceCity = '',
    this.currentCity = '',
    this.familyCity = '',
    this.addresses = const [],
    this.interests = const [],
    this.mutualConnections = const [],
    this.userAuth,
  });

  String get profileImageUrl {
    if (profileImg.isNotEmpty) {
      logger.w('Profile Image URL: ${UrlConst.imageBaseUrl}$profileImg');
      return '${UrlConst.imageBaseUrl}$profileImg';
    } else {
      return '';
    }
  }

  // Get country tag for hometown (address_type: 1)
  String get hometownCityCountryTag {
    try {
      final address = addresses.firstWhere((addr) => addr.addressType == 1);
      return address.countryTag;
    } catch (e) {
      return '';
    }
  }

  // Get country tag for birthplace (address_type: 2)
  String get birthplaceCityCountryTag {
    try {
      final address = addresses.firstWhere((addr) => addr.addressType == 2);
      return address.countryTag;
    } catch (e) {
      return '';
    }
  }

  // Get country tag for current/family city (address_type: 3)
  String get currentCityCountryTag {
    try {
      final address = addresses.firstWhere((addr) => addr.addressType == 3);
      return address.countryTag;
    } catch (e) {
      return '';
    }
  }

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json["id"] ?? 0,
    email: json["email"] ?? '',
    fName: json["f_name"] ?? '',
    lName: json["l_name"],
    address: json["address"] ?? '',
    lat: (json["lat"] ?? 0).toDouble(),
    long: (json["long"] ?? 0).toDouble(),
    loginType: json["login_type"] ?? 0,
    shortIntro: json["short_intro"] ?? '',
    interestsId: json["interests_id"] ?? '',
    currentAddressId: json["current_address_id"],
    langPreference: json["lang_preference"] ?? '',
    role: json["role"] ?? 0,
    profileImg: json["profile_img"] ?? '',
    isOnboardingComplete: json["is_onboarding_complete"] ?? 0,
    status: json["status"] ?? 0,
    dob: json["dob"] ?? '',
    age: json["age"] ?? 0,
    preferredRadius: json["preferred_radius"] ?? 0,
    isVerified: json["is_verified"] ?? 0,
    hometownCity: json["hometown_city"] ?? '',
    birthplaceCity: json["birthplace_city"] ?? '',
    currentCity: json["current_city"] ?? '',
    familyCity: json["family_city"] ?? '',
    addresses: List<Addresses>.from(
      (json["addresses"] ?? []).map((x) => Addresses.fromJson(x)),
    ),
    interests: List<UserInterestsModel>.from(
      (json["interests"] ?? []).map((x) => UserInterestsModel.fromJson(x)),
    ),
      mutualConnections: List<MutualConnections>.from(
        (json["mutual_connections"] ?? []).map((x) => MutualConnections.fromJson(x)),
      ),
    userAuth: UserAuth.fromJson(json["user_auth"] ?? {}),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "email": email,
    "f_name": fName,
    "l_name": lName,
    "address": address,
    "lat": lat,
    "long": long,
    "login_type": loginType,
    "short_intro": shortIntro,
    "interests_id": interestsId,
    "current_address_id": currentAddressId,
    "lang_preference": langPreference,
    "role": role,
    "profile_img": profileImg,
    "is_onboarding_complete": isOnboardingComplete,
    "status": status,
    "dob": dob,
    "age": age,
    "preferred_radius": preferredRadius,
    "is_verified": isVerified,
    "hometown_city": hometownCity,
    "birthplace_city": birthplaceCity,
    "current_city": currentCity,
    "family_city": familyCity,
    "addresses": List<dynamic>.from(addresses.map((x) => x.toJson())),
    "interests": List<dynamic>.from(interests.map((x) => x.toJson())),
    "mutual_connections": List<dynamic>.from(mutualConnections.map((x) => x.toJson())),
    "user_auth": userAuth?.toJson(),
  };
}

class Addresses {
  int id;
  int addressType;
  String? address;
  int countryId;
  int cityId;
  int stateId;
  String countryName;
  String countryTag;
  String stateName;
  String cityName;

  Addresses({
    this.id = 0,
    this.addressType = 0,
    this.address,
    this.countryId = 0,
    this.cityId = 0,
    this.stateId = 0,
    this.countryName = '',
    this.countryTag = '',
    this.stateName = '',
    this.cityName = '',
  });

  factory Addresses.fromJson(Map<String, dynamic> json) => Addresses(
    id: json["id"] ?? 0,
    addressType: json["address_type"] ?? 0,
    address: json["address"],
    countryId: json["country_id"] ?? 0,
    cityId: json["city_id"] ?? 0,
    stateId: json["state_id"] ?? 0,
    countryName: json["country_name"] ?? '',
    countryTag: json["country_tag"] ?? '',
    stateName: json["state_name"] ?? '',
    cityName: json["city_name"] ?? '',
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "address_type": addressType,
    "address": address,
    "country_id": countryId,
    "city_id": cityId,
    "state_id": stateId,
    "country_name": countryName,
    "country_tag": countryTag,
    "state_name": stateName,
    "city_name": cityName,
  };
}

class MutualConnections{
  int userId;
  String profileImg;
  String fName;
  String lName;
  String shortIntro;

  MutualConnections({
    this.userId = 0,
    this.profileImg='',
    this.fName = '',
    this.lName = '',
    this.shortIntro = '',
  });

  String get profileImageUrl {
    if (profileImg.isNotEmpty) {
      return '${UrlConst.imageBaseUrl}$profileImg';
    } else {
      return '';
    }
  }

  factory MutualConnections.fromJson(Map<String, dynamic> json) => MutualConnections(
    userId: json["user_id"] ?? 0,
    profileImg: json["profile_img"] ?? '',
    fName: json["f_name"] ?? '',
    lName: json["l_name"] ?? '',
    shortIntro: json["short_intro"] ?? '',
  );

  Map<String, dynamic> toJson() => {
    "user_id": userId,
    "profile_img": profileImg,
    "f_name": fName,
    "l_name": lName,
    "short_intro": shortIntro,
  };
}

class UserAuth {
  String apikey;
  String token;

  UserAuth({
    this.apikey = '',
    this.token = '',
  });

  factory UserAuth.fromJson(Map<String, dynamic> json) => UserAuth(
    apikey: json["apikey"] ?? '',
    token: json["token"] ?? '',
  );

  Map<String, dynamic> toJson() => {
    "apikey": apikey,
    "token": token,
  };
}