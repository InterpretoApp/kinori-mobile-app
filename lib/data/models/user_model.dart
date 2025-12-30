
class UserModel {
  User? user;
  String token;
  String apikey;

  UserModel({
     this.user,
     this.token='',
     this.apikey='',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    user: User.fromJson(json["user"]??{}),
    token: json["token"]??'',
    apikey: json["apikey"]??'',
  );

  Map<String, dynamic> toJson() => {
    "user": user?.toJson(),
    "token": token,
    "apikey": apikey,
  };
}

class User {
  int id;
  String email;
  String fName;
  String lName;
  int loginType;
  int role;
  int isOnboardingComplete;

  User({
     this.id=0,
     this.email='',
     this.fName='',
     this.lName='',
     this.loginType=0,
     this.role=0,
     this.isOnboardingComplete=0,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json["id"]??0,
    email: json["email"]??'',
    fName: json["f_name"]??'',
    lName: json["l_name"]??'',
    loginType: json["login_type"]??0,
    role: json["role"]??0,
    isOnboardingComplete: json["is_onboarding_complete"]??0,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "email": email,
    "f_name": fName,
    "l_name": lName,
    "login_type": loginType,
    "role": role,
    "is_onboarding_complete": isOnboardingComplete,
  };
}
