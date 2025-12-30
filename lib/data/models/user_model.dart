// To parse this JSON data, do
//
//     final userModel = userModelFromJson(jsonString);

import 'dart:convert';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {
  int id;
  String email;
  String fName;
  String lName;
  int loginType;
  int role;
  int isOnboardingComplete;
  UserAuth? userAuth;

  UserModel({
     this.id=0,
     this.email='',
     this.fName='',
     this.lName='',
     this.loginType=0,
     this.role=0,
     this.isOnboardingComplete=0,
     this.userAuth,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json["id"]??0,
    email: json["email"]??'',
    fName: json["f_name"]??'',
    lName: json["l_name"]??'',
    loginType: json["login_type"]??0,
    role: json["role"]??0,
    isOnboardingComplete: json["is_onboarding_complete"]??0,
    userAuth: UserAuth.fromJson(json["user_auth"]??{}),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "email": email,
    "f_name": fName,
    "l_name": lName,
    "login_type": loginType,
    "role": role,
    "is_onboarding_complete": isOnboardingComplete,
    "user_auth": userAuth?.toJson(),
  };
}

class UserAuth {
  String apikey;
  String token;

  UserAuth({
     this.apikey='',
     this.token='',
  });

  factory UserAuth.fromJson(Map<String, dynamic> json) => UserAuth(
    apikey: json["apikey"]??'',
    token: json["token"]??'',
  );

  Map<String, dynamic> toJson() => {
    "apikey": apikey,
    "token": token,
  };
}
