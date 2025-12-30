class CountryModel {
  int id;
  String name;
  String iso2;
  String iso3;
  String phoneCode;
  String capital;
  String currency;
  String currencySymbol;
  String emoji;

  CountryModel({
    this.id = 0,
    this.name = '',
    this.iso2 = '',
    this.iso3 = '',
    this.phoneCode = '',
    this.capital = '',
    this.currency = '',
    this.currencySymbol = '',
    this.emoji = '',
  });

  factory CountryModel.fromJson(Map<String, dynamic> json) => CountryModel(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    iso2: json['iso2'] ?? '',
    iso3: json['iso3'] ?? '',
    phoneCode: json['phonecode'] ?? '',
    capital: json['capital'] ?? '',
    currency: json['currency'] ?? '',
    currencySymbol: json['currency_symbol'] ?? '',
    emoji: json['emoji'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'iso2': iso2,
    'iso3': iso3,
    'phonecode': phoneCode,
    'capital': capital,
    'currency': currency,
    'currency_symbol': currencySymbol,
    'emoji': emoji,
  };
}
