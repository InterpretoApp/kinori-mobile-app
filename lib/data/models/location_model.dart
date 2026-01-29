import 'package:flutter_kinori/data/models/state_model.dart';

import 'city_model.dart';
import 'country_model.dart';

class LocationModel {
  CountryModel? countryModel;
  StateModel? stateModel;
  CityModel? cityModel;

  LocationModel({
    this.countryModel,
    this.stateModel,
    this.cityModel,
  });

  bool get isValid =>
      countryModel != null && stateModel != null && cityModel != null;

  void clear() {
    countryModel = null;
    stateModel = null;
    cityModel = null;
  }
}


/*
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
*/
