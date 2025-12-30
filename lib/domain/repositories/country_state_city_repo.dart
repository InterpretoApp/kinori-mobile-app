import '../../core/constants/api_response_constants.dart';

abstract class CountryStateCityRepo {
  Future<ApiResponse> getCountryList();

  Future<ApiResponse> getStateList({
    required int countryId,
  });

  Future<ApiResponse> getCityList({
    required int stateId,
  });
}
