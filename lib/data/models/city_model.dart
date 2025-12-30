class CityModel {
  int id;
  String name;
  int stateId;
  int countryId;
  String stateName;
  String countryName;

  CityModel({
    this.id = 0,
    this.name = '',
    this.stateId = 0,
    this.countryId = 0,
    this.stateName = '',
    this.countryName = '',
  });

  factory CityModel.fromJson(Map<String, dynamic> json) => CityModel(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    stateId: json['state_id'] ?? 0,
    countryId: json['country_id'] ?? 0,
    stateName: json['state_name'] ?? '',
    countryName: json['country_name'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'state_id': stateId,
    'country_id': countryId,
    'state_name': stateName,
    'country_name': countryName,
  };
}
