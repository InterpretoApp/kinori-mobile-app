class LocationModel {
  String country;
  String state;
  String city;

  LocationModel({
    this.country = '',
    this.state = '',
    this.city = '',
  });

  bool get isValid =>
      country.isNotEmpty && state.isNotEmpty && city.isNotEmpty;

  void clear() {
    country = '';
    state = '';
    city = '';
  }

  @override
  String toString() =>
      'Country: $country, State: $state, City: $city';
}
