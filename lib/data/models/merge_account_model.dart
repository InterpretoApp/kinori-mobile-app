class MergeAccountInfo {
  final int loginType; // 1=email, 2=google, 3=apple
  final bool canMerge;
  final bool needsPassword;

  MergeAccountInfo({
     this.loginType=0,
     this.canMerge=false,
     this.needsPassword=false,
  });

  factory MergeAccountInfo.fromJson(Map<String, dynamic> json) {
    return MergeAccountInfo(
      loginType: json['loginType']??0,
      canMerge: json['canMerge']??false,
      needsPassword: json['needsPassword']??false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'loginType': loginType,
      'canMerge': canMerge,
      'needsPassword': needsPassword,
    };
  }
}
