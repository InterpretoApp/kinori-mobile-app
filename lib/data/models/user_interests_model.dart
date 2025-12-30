// To parse this JSON data, do
//
//     final userInterestsModel = userInterestsModelFromJson(jsonString);

import 'dart:convert';

UserInterestsModel userInterestsModelFromJson(String str) => UserInterestsModel.fromJson(json.decode(str));

String userInterestsModelToJson(UserInterestsModel data) => json.encode(data.toJson());

class UserInterestsModel {
  int id;
  String interest;
  int status;

  UserInterestsModel({
     this.id=0,
     this.interest='',
     this.status=0,
  });

  factory UserInterestsModel.fromJson(Map<String, dynamic> json) => UserInterestsModel(
    id: json["id"]??0,
    interest: json["interest"]??'',
    status: json["status"]??0,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "interest": interest,
    "status": status,
  };
}
