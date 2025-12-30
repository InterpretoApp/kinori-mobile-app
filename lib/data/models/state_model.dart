class StateModel {
  int id;
  String name;
  int countryId;
  String countryCode;
  String countryName;

  StateModel({
    this.id = 0,
    this.name = '',
    this.countryId = 0,
    this.countryCode = '',
    this.countryName = '',
  });

  factory StateModel.fromJson(Map<String, dynamic> json) => StateModel(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    countryId: json['country_id'] ?? 0,
    countryCode: json['country_code'] ?? '',
    countryName: json['country_name'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'country_id': countryId,
    'country_code': countryCode,
    'country_name': countryName,
  };
}
